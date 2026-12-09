import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/config/route_name.dart';
import '../../../../../core/widgets/buyer_catalog_style.dart' show CatalogPhoto;
import '../../../../../core/widgets/buyer_loading.dart';
import '../../../../../core/widgets/seller_style.dart';
import '../../../main/presentation/cubit/seller_main_cubit.dart';
import '../cubit/user_cubit.dart';
import '../cubit/user_state.dart';

class SellerUserScreen extends StatelessWidget {
  const SellerUserScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SellerUserCubit()..loadUserInfo(),
    child: const _SellerUserView(),
  );
}

class _SellerUserView extends StatelessWidget {
  const _SellerUserView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SellerUserCubit>();
    final tabs = context.read<SellerMainCubit?>();
    return Scaffold(
      backgroundColor: sellerCanvas,
      body: BlocConsumer<SellerUserCubit, SellerUserState>(
        listener: (context, state) {
          if (state.isLoggedOut) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(RouteName.login, (_) => false);
          } else if (state.errorMessage case final message?) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) {
          final info = state.sellerInfo;
          return Column(
            children: [
              SellerTopBar(
                'GIAN HÀNG CỦA TÔI',
                center: true,
                onBack: tabs == null
                    ? Navigator.of(context).maybePop
                    : () => tabs.changeTab(0),
              ),
              Expanded(
                child: state.isLoading && info == null
                    ? const BuyerLoading(message: 'Đang tải thông tin…')
                    : info == null
                    ? Center(
                        child: TextButton(
                          onPressed: cubit.refreshData,
                          child: const Text('Tải lại thông tin'),
                        ),
                      )
                    : RefreshIndicator(
                        color: sellerGreen,
                        onRefresh: cubit.refreshData,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            if (state.isLoading)
                              const LinearProgressIndicator(color: sellerGreen),
                            _shop(context, info),
                            const SizedBox(height: 12),
                            _info(context, info, cubit),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _shop(BuildContext context, SellerInfo info) {
    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 13),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 2.05,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(
                    flex: 2,
                    child: CatalogPhoto(
                      'assets/img/shop_header_banner.png',
                      placeholder: Icons.storefront,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Expanded(
                          child: CatalogPhoto(
                            'assets/img/shop_seller_1.png',
                            placeholder: Icons.storefront,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Expanded(
                          child: CatalogPhoto(
                            'assets/img/shop_seller_2.png',
                            placeholder: Icons.storefront,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _showImageSourceDialog(context),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFF939CA8),
                    foregroundColor: Colors.white,
                    backgroundImage: info.avatarUrl.startsWith('http')
                        ? NetworkImage(info.avatarUrl)
                        : null,
                    child: info.avatarUrl.startsWith('http')
                        ? null
                        : Text(
                            info.shopName.trim().isEmpty
                                ? '?'
                                : info.shopName.trim()[0].toUpperCase(),
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    info.shopName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.star, color: Color(0xFFF1BB12), size: 17),
                Text(info.rating.toStringAsFixed(1)),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${info.productCount} sản phẩm',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Danh mục sản phẩm',
                  enabled: info.categories.isNotEmpty,
                  itemBuilder: (context) => [
                    for (final category in info.categories)
                      PopupMenuItem(enabled: false, child: Text(category)),
                  ],
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Text('Danh mục'),
                        Icon(Icons.expand_more, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Đã bán ${info.soldCount} đơn hàng',
                style: const TextStyle(color: sellerMuted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(BuildContext context, SellerInfo info, SellerUserCubit cubit) {
    return ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          _row(
            info.fullName,
            () => _showEditDialog(
              context,
              'Họ và tên',
              info.fullName,
              (text) => cubit.updateProfile(fullName: text),
            ),
          ),
          _row('Chợ: ${info.marketName}'),
          _row('Số lô: ${info.stallNumber}'),
          _row(
            'Số tài khoản: ${info.accountNumber}',
            () => _showEditDialog(
              context,
              'Số tài khoản',
              info.accountNumber,
              (text) => cubit.updateProfile(bankAccount: text),
            ),
          ),
          _row(
            'Ngân hàng: ${info.bankName}',
            () => _showEditDialog(
              context,
              'Ngân hàng',
              info.bankName,
              (text) => cubit.updateProfile(bankName: text),
            ),
          ),
          _row(
            'Số điện thoại: ${info.phoneNumber}',
            () => _showEditDialog(
              context,
              'Số điện thoại',
              info.phoneNumber,
              (text) => cubit.updateProfile(phone: text),
            ),
          ),
          const SizedBox(height: 7),
          TextButton(
            onPressed: cubit.logout,
            style: TextButton.styleFrom(foregroundColor: sellerGreen),
            child: const Text(
              'Đăng xuất',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _row(String text, [VoidCallback? onTap]) => ListTile(
    dense: true,
    onTap: onTap,
    title: Text(
      text,
      style: const TextStyle(color: sellerInk, fontWeight: FontWeight.w600),
    ),
    trailing: onTap == null
        ? null
        : const Icon(Icons.edit_outlined, size: 18, color: sellerInk),
  );

  Future<void> _showEditDialog(
    BuildContext context,
    String title,
    String initialValue,
    ValueChanged<String> onSave,
  ) async {
    var value = initialValue == 'Chưa cập nhật' ? '' : initialValue;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chỉnh sửa $title'),
        content: TextFormField(
          initialValue: value,
          onChanged: (text) => value = text,
          decoration: InputDecoration(
            hintText: 'Nhập $title mới',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(value.trim());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26CD3A),
            ),
            child: const Text('Lưu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      if (context.mounted) {
        context.read<SellerUserCubit>().updateShopAvatar(pickedFile);
      }
    }
  }
}
