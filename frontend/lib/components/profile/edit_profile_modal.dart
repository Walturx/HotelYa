// lib/components/profile/edit_profile_modal.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hotel_ya/cubits/profile/profile_cubit.dart';
import 'package:hotel_ya/models/user_model.dart';

class EditProfileModal extends StatefulWidget {
  /// Usuario actual con el que se prellenan los campos.
  final UserModel user;

  const EditProfileModal({super.key, required this.user});

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  /// Los TextEditingController son estado de UI -> viven en el widget,
  /// no en el cubit (buena práctica).
  late final TextEditingController _nameController;
  late final TextEditingController _lastnameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _documentController;
  late final TextEditingController _avatarController;

  /// Preview local del avatar (estado de UI -> setState).
  late String _previewAvatar;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _nameController = TextEditingController(text: user.name);
    _lastnameController = TextEditingController(text: user.lastname);
    _phoneController = TextEditingController(text: user.phone);
    _nationalityController = TextEditingController(text: user.nationality);
    _documentController = TextEditingController(text: user.documentNumber);
    _avatarController = TextEditingController(text: user.avatarUrl);
    _previewAvatar = user.avatarUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastnameController.dispose();
    _phoneController.dispose();
    _nationalityController.dispose();
    _documentController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  void _save() {
    final updated = widget.user.copyWith(
      name: _nameController.text,
      lastname: _lastnameController.text,
      phone: _phoneController.text,
      nationality: _nationalityController.text,
      documentNumber: _documentController.text,
      avatarUrl: _avatarController.text,
    );

    context.read<ProfileCubit>().updateProfile(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Perfil actualizado correctamente")),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TITLE
              const Text(
                "Editar Perfil",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              /// PREVIEW AVATAR
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: _previewAvatar.isNotEmpty
                          ? NetworkImage(_previewAvatar)
                          : null,
                      child: _previewAvatar.isEmpty
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4AF37),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _buildField(
                controller: _avatarController,
                label: "Avatar URL",
                onChanged: (value) => setState(() => _previewAvatar = value),
              ),
              _buildField(controller: _nameController, label: "Nombre"),
              _buildField(controller: _lastnameController, label: "Apellido"),
              _buildField(
                controller: _phoneController,
                label: "Teléfono",
                keyboardType: TextInputType.phone,
              ),
              _buildField(
                controller: _documentController,
                label: "Documento",
                enabled: false,
              ),
              _buildField(
                controller: _nationalityController,
                label: "Nacionalidad",
              ),

              const SizedBox(height: 30),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Guardar Cambios",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    void Function(String)? onChanged,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          // Campo bloqueado: mostramos un candado y un texto de ayuda.
          suffixIcon: enabled ? null : const Icon(Icons.lock_outline, size: 20),
          helperText: enabled ? null : 'El documento no se puede modificar',
          filled: !enabled,
          fillColor: enabled ? null : Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
