import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/establishment_model.dart';
import '../../services/establishment_service.dart';

class EstablishmentFormScreen extends StatefulWidget {
  const EstablishmentFormScreen({super.key, this.initial});

  final EstablishmentModel? initial;

  @override
  State<EstablishmentFormScreen> createState() =>
      _EstablishmentFormScreenState();
}

class _EstablishmentFormScreenState extends State<EstablishmentFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final EstablishmentService _service = EstablishmentService();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nombreController;
  late final TextEditingController _nitController;
  late final TextEditingController _direccionController;
  late final TextEditingController _telefonoController;

  File? _selectedLogo;
  bool _isSubmitting = false;
  String _errorMessage = '';

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final EstablishmentModel? initial = widget.initial;
    _nombreController = TextEditingController(text: initial?.nombre ?? '');
    _nitController = TextEditingController(text: initial?.nit ?? '');
    _direccionController = TextEditingController(
      text: initial?.direccion ?? '',
    );
    _telefonoController = TextEditingController(text: initial?.telefono ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _nitController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = '';
    });

    try {
      if (_isEdit) {
        await _service.updateEstablishment(
          id: widget.initial!.id,
          nombre: _nombreController.text.trim(),
          nit: _nitController.text.trim(),
          direccion: _direccionController.text.trim(),
          telefono: _telefonoController.text.trim(),
          logo: _selectedLogo,
        );
      } else {
        await _service.createEstablishment(
          nombre: _nombreController.text.trim(),
          nit: _nitController.text.trim(),
          direccion: _direccionController.text.trim(),
          telefono: _telefonoController.text.trim(),
          logo: _selectedLogo,
        );
      }

      if (!mounted) {
        return;
      }

      context.pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
        _errorMessage = _isEdit
            ? 'No se pudo actualizar el establecimiento.'
            : 'No se pudo crear el establecimiento.';
      });
    }
  }

  Future<void> _pickLogo(ImageSource source) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
      );
      if (file == null) {
        return;
      }
      setState(() {
        _selectedLogo = File(file.path);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo seleccionar la imagen.')),
      );
    }
  }

  Future<void> _chooseImageSource() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Galeria'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickLogo(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Camara'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickLogo(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _clearSelectedImage() {
    setState(() {
      _selectedLogo = null;
    });
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/establishments');
  }

  @override
  Widget build(BuildContext context) {
    final String title = _isEdit
        ? 'Editar establecimiento'
        : 'Crear establecimiento';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        title: Text(title),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth > 720
                        ? 720
                        : constraints.maxWidth,
                  ),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Informacion general',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _LogoSection(
                              selectedLogo: _selectedLogo,
                              existingLogo: widget.initial?.logo ?? '',
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: <Widget>[
                                OutlinedButton.icon(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _chooseImageSource,
                                  icon: const Icon(Icons.add_a_photo_outlined),
                                  label: const Text('Seleccionar logo'),
                                ),
                                TextButton.icon(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _clearSelectedImage,
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Quitar seleccionado'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _InputField(
                              controller: _nombreController,
                              label: 'Nombre',
                              icon: Icons.storefront_outlined,
                            ),
                            _InputField(
                              controller: _nitController,
                              label: 'NIT',
                              icon: Icons.badge_outlined,
                            ),
                            _InputField(
                              controller: _direccionController,
                              label: 'Direccion',
                              icon: Icons.location_on_outlined,
                            ),
                            _InputField(
                              controller: _telefonoController,
                              label: 'Telefono',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                            if (_errorMessage.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                _errorMessage,
                                style: const TextStyle(
                                  color: Color(0xFFB91C1C),
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _isSubmitting ? null : _submit,
                                icon: _isSubmitting
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        _isEdit
                                            ? Icons.save_outlined
                                            : Icons.add_circle_outline,
                                      ),
                                label: Text(
                                  _isSubmitting
                                      ? 'Guardando...'
                                      : _isEdit
                                      ? 'Guardar cambios'
                                      : 'Crear establecimiento',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (String? value) {
          if (value == null || value.trim().isEmpty) {
            return 'Este campo es obligatorio';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class _LogoSection extends StatelessWidget {
  const _LogoSection({required this.selectedLogo, required this.existingLogo});

  final File? selectedLogo;
  final String existingLogo;

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (selectedLogo != null) {
      child = Image.file(selectedLogo!, fit: BoxFit.cover);
    } else {
      final String url = _logoUrl(existingLogo);
      if (url.isEmpty) {
        child = const Icon(
          Icons.image_outlined,
          size: 38,
          color: Color(0xFF64748B),
        );
      } else {
        child = Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder:
              (
                BuildContext context,
                Widget child,
                ImageChunkEvent? loadingProgress,
              ) {
                if (loadingProgress == null) {
                  return child;
                }
                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.broken_image_outlined,
              size: 38,
              color: Color(0xFF64748B),
            );
          },
        );
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        height: 180,
        color: const Color(0xFFE2E8F0),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  String _logoUrl(String value) {
    final String clean = value.trim();
    if (clean.isEmpty) {
      return '';
    }
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }
    return 'https://parking.visiontic.com.co/storage/$clean';
  }
}
