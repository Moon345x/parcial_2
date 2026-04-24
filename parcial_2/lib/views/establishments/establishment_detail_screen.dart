import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../models/establishment_model.dart';
import '../../services/establishment_service.dart';
import 'establishment_form_screen.dart';

enum _DetailStatus { loading, success, error }

class EstablishmentDetailScreen extends StatefulWidget {
  const EstablishmentDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<EstablishmentDetailScreen> createState() =>
      _EstablishmentDetailScreenState();
}

class _EstablishmentDetailScreenState extends State<EstablishmentDetailScreen> {
  final EstablishmentService _service = EstablishmentService();

  _DetailStatus _status = _DetailStatus.loading;
  EstablishmentModel? _item;
  String _errorMessage = '';
  bool _isDeleting = false;

  int? get _parsedId => int.tryParse(widget.id);

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final int? id = _parsedId;
    if (id == null) {
      setState(() {
        _status = _DetailStatus.error;
        _errorMessage = 'El identificador del establecimiento no es valido.';
      });
      return;
    }

    setState(() {
      _status = _DetailStatus.loading;
      _errorMessage = '';
    });

    try {
      final EstablishmentModel establishment = await _service
          .getEstablishmentById(id);

      if (!mounted) {
        return;
      }

      setState(() {
        _item = establishment;
        _status = _DetailStatus.success;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _status = _DetailStatus.error;
        _errorMessage = 'No fue posible cargar el detalle del establecimiento.';
      });
    }
  }

  Future<void> _openEdit() async {
    final EstablishmentModel? current = _item;
    if (current == null) {
      return;
    }

    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EstablishmentFormScreen(initial: current),
      ),
    );

    if (changed == true && mounted) {
      context.pop(true);
    }
  }

  Future<void> _confirmDelete() async {
    final EstablishmentModel? current = _item;
    if (current == null || _isDeleting) {
      return;
    }

    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Eliminar establecimiento'),
              content: Text(
                'Esta accion eliminara "${current.nombre}". ¿Deseas continuar?',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFB91C1C),
                  ),
                  child: const Text('Eliminar'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      await _service.deleteEstablishment(current.id);
      if (!mounted) {
        return;
      }
      context.pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isDeleting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No fue posible eliminar el establecimiento.'),
        ),
      );
    }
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
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        title: const Text('Detalle del establecimiento'),
      ),
      body: switch (_status) {
        _DetailStatus.loading => Skeletonizer(
          enabled: true,
          child: _DetailContent(
            establishment: EstablishmentModel(
              id: 0,
              nombre: 'Nombre ejemplo',
              nit: '900000123',
              direccion: 'Direccion ejemplo',
              telefono: '3001234567',
              logo: '',
            ),
            deleting: false,
            onEdit: () {},
            onDelete: () {},
          ),
        ),
        _DetailStatus.error => _DetailError(
          message: _errorMessage,
          onRetry: _loadDetail,
        ),
        _DetailStatus.success => _DetailContent(
          establishment: _item!,
          deleting: _isDeleting,
          onEdit: _openEdit,
          onDelete: _confirmDelete,
        ),
      },
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.establishment,
    required this.deleting,
    required this.onEdit,
    required this.onDelete,
  });

  final EstablishmentModel establishment;
  final bool deleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: _LogoPreview(
                          logo: establishment.logo,
                          size: 110,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _Field(label: 'Nombre', value: establishment.nombre),
                      _Field(label: 'NIT', value: establishment.nit),
                      _Field(
                        label: 'Direccion',
                        value: establishment.direccion,
                      ),
                      _Field(label: 'Telefono', value: establishment.telefono),
                      _Field(label: 'Logo', value: establishment.logo),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: deleting ? null : onEdit,
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Editar'),
                          ),
                          FilledButton.icon(
                            onPressed: deleting ? null : onDelete,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFB91C1C),
                            ),
                            icon: deleting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.delete_outline),
                            label: Text(
                              deleting ? 'Eliminando...' : 'Eliminar',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LogoPreview extends StatelessWidget {
  const _LogoPreview({required this.logo, required this.size});

  final String logo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String imageUrl = _logoUrl(logo);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFE2E8F0),
        child: imageUrl.isEmpty
            ? const Icon(Icons.storefront_outlined, size: 40)
            : Image.network(
                imageUrl,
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
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.storefront_outlined, size: 40);
                },
              ),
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

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? 'Sin informacion' : value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.error_outline, size: 42),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
