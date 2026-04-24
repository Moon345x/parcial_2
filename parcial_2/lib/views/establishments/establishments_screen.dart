import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../core/constants/app_routes.dart';
import '../../models/establishment_model.dart';
import '../../services/establishment_service.dart';
import 'establishment_form_screen.dart';

enum _EstablishmentsStatus { loading, success, error }

class EstablishmentsScreen extends StatefulWidget {
  const EstablishmentsScreen({super.key});

  @override
  State<EstablishmentsScreen> createState() => _EstablishmentsScreenState();
}

class _EstablishmentsScreenState extends State<EstablishmentsScreen> {
  final EstablishmentService _service = EstablishmentService();

  _EstablishmentsStatus _status = _EstablishmentsStatus.loading;
  List<EstablishmentModel> _items = const <EstablishmentModel>[];
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadEstablishments();
  }

  Future<void> _loadEstablishments() async {
    setState(() {
      _status = _EstablishmentsStatus.loading;
      _errorMessage = '';
    });

    try {
      final List<EstablishmentModel> establishments = await _service
          .getEstablishments();

      if (!mounted) {
        return;
      }

      setState(() {
        _items = establishments;
        _status = _EstablishmentsStatus.success;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _status = _EstablishmentsStatus.error;
        _errorMessage =
            'No fue posible cargar los establecimientos. Intenta nuevamente.';
      });
    }
  }

  Future<void> _openCreateForm() async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const EstablishmentFormScreen()),
    );

    if (changed == true) {
      await _loadEstablishments();
    }
  }

  Future<void> _openDetail(EstablishmentModel establishment) async {
    final bool? changed = await context.pushNamed<bool>(
      AppRoutes.establishmentDetailName,
      pathParameters: <String, String>{'id': establishment.id.toString()},
    );

    if (changed == true) {
      await _loadEstablishments();
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.homePath);
  }

  @override
  Widget build(BuildContext context) {
    final List<EstablishmentModel> skeletonItems =
        List<EstablishmentModel>.generate(
          6,
          (int index) => EstablishmentModel(
            id: index,
            nombre: 'Establecimiento Demo $index',
            nit: '900000$index',
            direccion: 'Direccion de ejemplo #$index',
            telefono: '30000000$index',
            logo: '',
          ),
        );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        title: const Text('Establecimientos'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Crear'),
      ),
      body: switch (_status) {
        _EstablishmentsStatus.loading => Skeletonizer(
          enabled: true,
          child: _EstablishmentsList(
            items: skeletonItems,
            onTap: (_) {},
            onRefresh: _loadEstablishments,
          ),
        ),
        _EstablishmentsStatus.error => _FriendlyErrorState(
          message: _errorMessage,
          onRetry: _loadEstablishments,
        ),
        _EstablishmentsStatus.success =>
          _items.isEmpty
              ? _EmptyState(onCreate: _openCreateForm)
              : _EstablishmentsList(
                  items: _items,
                  onTap: _openDetail,
                  onRefresh: _loadEstablishments,
                ),
      },
    );
  }
}

class _EstablishmentsList extends StatelessWidget {
  const _EstablishmentsList({
    required this.items,
    required this.onTap,
    required this.onRefresh,
  });

  final List<EstablishmentModel> items;
  final ValueChanged<EstablishmentModel> onTap;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: items.length,
        itemBuilder: (BuildContext context, int index) {
          final EstablishmentModel establishment = items[index];
          return _EstablishmentCard(
            establishment: establishment,
            onTap: () => onTap(establishment),
          );
        },
      ),
    );
  }
}

class _EstablishmentCard extends StatelessWidget {
  const _EstablishmentCard({required this.establishment, required this.onTap});

  final EstablishmentModel establishment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _LogoAvatar(logo: establishment.logo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      establishment.nombre.isEmpty
                          ? 'Sin nombre'
                          : establishment.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.badge_outlined,
                      text: 'NIT: ${establishment.nit}',
                    ),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: establishment.direccion,
                    ),
                    _InfoRow(
                      icon: Icons.call_outlined,
                      text: establishment.telefono,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoAvatar extends StatelessWidget {
  const _LogoAvatar({required this.logo});

  final String logo;

  @override
  Widget build(BuildContext context) {
    final String imageUrl = _logoUrl(logo);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 68,
        height: 68,
        color: const Color(0xFFE2E8F0),
        child: imageUrl.isEmpty
            ? const Icon(Icons.storefront_outlined, color: Color(0xFF475569))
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
                  return const Icon(
                    Icons.storefront_outlined,
                    color: Color(0xFF475569),
                  );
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 15, color: const Color(0xFF64748B)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text.isEmpty ? 'Sin informacion' : text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendlyErrorState extends StatelessWidget {
  const _FriendlyErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.cloud_off_rounded, size: 44),
              const SizedBox(height: 12),
              const Text(
                'No pudimos cargar los datos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(color: Color(0xFF475569)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final Future<void> Function() onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.storefront_outlined, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Aun no hay establecimientos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Crea el primero para comenzar a gestionar el modulo.',
              style: TextStyle(color: Color(0xFF475569)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Crear establecimiento'),
            ),
          ],
        ),
      ),
    );
  }
}
