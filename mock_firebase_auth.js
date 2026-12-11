class AuthFailure extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const unavailable = () => new AuthFailure(503, 'Dịch vụ đăng nhập chưa sẵn sàng. Vui lòng thử lại sau.');
const wrongCredentials = () => new AuthFailure(401, 'Sai email hoặc mật khẩu.');

function normalizeEmail(value) {
  return typeof value === 'string' ? value.trim().toLowerCase() : '';
}

function createFirebaseAuth({ projectId, apiKey, emulatorHost }) {
  if (!projectId) throw new Error('Thiếu FIREBASE_PROJECT_ID cho Firebase Authentication.');
  if (!apiKey && !emulatorHost) throw new Error('Thiếu FIREBASE_WEB_API_KEY.');

  const { initializeApp } = require('firebase-admin/app');
  const { getAuth } = require('firebase-admin/auth');
  const { getFirestore } = require('firebase-admin/firestore');
  const app = initializeApp({ projectId }, 'dngo-auth');
  const auth = getAuth(app);
  const profiles = getFirestore(app).collection('dngo_users');

  async function authenticateWithFirebase(service, endpoint, body) {
    const host = emulatorHost ? `http://${emulatorHost}/${service}` : `https://${service}`;
    const url = new URL(host + endpoint);
    url.searchParams.set('key', apiKey || 'demo-key');
    let response;
    let data;
    try {
      response = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': body instanceof URLSearchParams ? 'application/x-www-form-urlencoded' : 'application/json' },
        body: body instanceof URLSearchParams ? body : JSON.stringify(body),
        signal: AbortSignal.timeout(12000),
      });
      data = await response.json();
    } catch (_) {
      throw unavailable();
    }

    if (response.ok) return data;
    const code = data.error?.message?.split(/[: ]/)[0];
    if (code === 'EMAIL_EXISTS') throw new AuthFailure(409, 'Email đã được đăng ký.');
    if (['INVALID_EMAIL', 'WEAK_PASSWORD', 'PASSWORD_DOES_NOT_MEET_REQUIREMENTS'].includes(code)) {
      throw new AuthFailure(400, 'Email hoặc mật khẩu không hợp lệ.');
    }
    if (['EMAIL_NOT_FOUND', 'INVALID_PASSWORD', 'INVALID_LOGIN_CREDENTIALS', 'USER_DISABLED',
      'INVALID_REFRESH_TOKEN', 'TOKEN_EXPIRED', 'USER_NOT_FOUND', 'INVALID_GRANT'].includes(code)) {
      throw wrongCredentials();
    }
    if (response.status === 429 || code === 'TOO_MANY_ATTEMPTS_TRY_LATER') {
      throw new AuthFailure(429, 'Có quá nhiều yêu cầu. Vui lòng thử lại sau.');
    }
    throw unavailable();
  }

  async function readProfile(uid) {
    const document = await profiles.doc(uid).get();
    if (!document.exists) throw new AuthFailure(403, 'Tài khoản chưa hoàn tất đăng ký DNGO.');
    return { ...document.data(), firebase_uid: uid };
  }

  async function verify(token) {
    let user;
    try {
      user = await auth.verifyIdToken(token, true);
    } catch (error) {
      if (['auth/argument-error', 'auth/invalid-id-token', 'auth/id-token-expired',
        'auth/id-token-revoked', 'auth/user-disabled', 'auth/user-not-found'].includes(error.code)) {
        throw new AuthFailure(401, 'Phiên đăng nhập đã hết hạn hoặc không hợp lệ.');
      }
      throw unavailable();
    }
    return readProfile(user.uid);
  }

  const signIn = (email, password) => authenticateWithFirebase(
    'identitytoolkit.googleapis.com', '/v1/accounts:signInWithPassword', {
      email, password, returnSecureToken: true,
    },
  );

  function session(credentials, profile) {
    return {
      token: credentials.idToken ?? credentials.id_token,
      refresh_token: credentials.refreshToken ?? credentials.refresh_token,
      expires_in: Number(credentials.expiresIn ?? credentials.expires_in),
      data: profile,
    };
  }

  async function register(body) {
    const email = normalizeEmail(body.ten_dang_nhap ?? body.username);
    const password = body.mat_khau ?? body.password;
    const fullName = typeof body.ten_nguoi_dung === 'string' ? body.ten_nguoi_dung.trim() : '';
    const role = body.role ?? 'nguoi_mua';
    if (email.length > 254 || !/^\S+@\S+\.\S+$/.test(email) || typeof password !== 'string' ||
        password.length < 6 || password.length > 128 || !fullName || fullName.length > 120 ||
        !['nguoi_mua', 'nguoi_ban'].includes(role)) {
      throw new AuthFailure(400, 'Thông tin đăng ký không hợp lệ.');
    }
    const credentials = await authenticateWithFirebase('identitytoolkit.googleapis.com', '/v1/accounts:signUp', {
      email, password, returnSecureToken: true,
    });
    const uid = credentials.localId;
    const contact = (value, limit) => typeof value === 'string' ? value.trim().slice(0, limit) : '';
    const phone = contact(body.sdt, 25);
    const address = contact(body.dia_chi, 300);
    const gender = contact(body.gioi_tinh, 8);
    const stallId = 'GH-' + uid;
    const profile = {
      user_id: uid, sub: uid, ma_nguoi_dung: uid,
      email, login_name: email, ten_dang_nhap: email,
      user_name: fullName, ten_nguoi_dung: fullName,
      role, vai_tro: role,
      ...(role === 'nguoi_mua' ? { buyer_id: uid } : {
        seller_id: uid, stall_id: stallId, ma_gian_hang: stallId,
      }),
      phone, sdt: phone, address, dia_chi: address, gender, gioi_tinh: gender,
    };
    try {
      await profiles.doc(uid).create(profile);
    } catch (error) {
      // A lost response can mean Firestore committed even though the call failed.
      const saved = await profiles.doc(uid).get();
      if (saved.exists) return session(credentials, { ...saved.data(), firebase_uid: uid });
      // Roll back only the account created by this signup using its own ID token.
      await authenticateWithFirebase('identitytoolkit.googleapis.com', '/v1/accounts:delete', {
        idToken: credentials.idToken,
      });
      throw unavailable();
    }
    return session(credentials, { ...profile, firebase_uid: uid });
  }

  async function login(body) {
    const email = normalizeEmail(body.ten_dang_nhap ?? body.username);
    const password = body.mat_khau ?? body.password;
    if (!email || typeof password !== 'string' || !password) throw wrongCredentials();
    const credentials = await signIn(email, password);
    return session(credentials, await verify(credentials.idToken));
  }

  async function refresh(token) {
    if (typeof token !== 'string' || !token) throw wrongCredentials();
    const credentials = await authenticateWithFirebase('securetoken.googleapis.com', '/v1/token',
      new URLSearchParams({ grant_type: 'refresh_token', refresh_token: token }));
    const result = session(credentials, await verify(credentials.id_token));
    return { ...result, access_token: result.token };
  }

  async function updateProfile(profile, fields) {
    await profiles.doc(profile.firebase_uid).update(fields);
    return { ...profile, ...fields };
  }

  async function changePassword(profile, body) {
    const value = body.new_password;
    if (typeof body.current_password !== 'string' || typeof value !== 'string' || value.length < 8 ||
        value.length > 128 || !/[a-z]/.test(value) || !/[A-Z]/.test(value) || !/\d/.test(value) || !/[^A-Za-z0-9\s]/.test(value)) {
      throw new AuthFailure(400, 'Mật khẩu mới cần 8–128 ký tự, chữ hoa, chữ thường, số và ký tự đặc biệt.');
    }
    const credentials = await signIn(profile.email, body.current_password);
    if (credentials.localId !== profile.firebase_uid) throw wrongCredentials();
    await authenticateWithFirebase('identitytoolkit.googleapis.com', '/v1/accounts:update',
      { idToken: credentials.idToken, password: value });
  }

  return { register, login, refresh, verify, updateProfile, changePassword };
}

module.exports = { createFirebaseAuth, AuthFailure };
