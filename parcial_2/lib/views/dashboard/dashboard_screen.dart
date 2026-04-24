import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../core/constants/app_routes.dart';
import '../../services/accident_service.dart';
import '../../services/establishment_service.dart';
import '../../widgets/dashboard/action_card.dart';
import '../../widgets/dashboard/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AccidentService _accidentService = AccidentService();
  final EstablishmentService _establishmentService = EstablishmentService();

  bool _isLoading = true;
  int _totalAccidents = 0;
  int _totalEstablishments = 0;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final List<dynamic> results =
          await Future.wait<dynamic>(<Future<dynamic>>[
            _accidentService.getAccidents(),
            _establishmentService.getEstablishments(),
          ]);

      final int accidentsCount = (results[0] as List).length;
      final int establishmentsCount = (results[1] as List).length;

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _totalAccidents = accidentsCount;
        _totalEstablishments = establishmentsCount;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = 'No fue posible cargar el resumen del dashboard.';
      });
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String accidentsSummary = _isLoading
        ? '0'
        : _totalAccidents.toString();
    final String establishmentsSummary = _isLoading
        ? '0'
        : _totalEstablishments.toString();

    final Widget errorBanner = _errorMessage.isEmpty
        ? const SizedBox.shrink()
        : Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F2),
              border: Border.all(color: const Color(0xFFFECACA)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.info_outline, color: Color(0xFFB91C1C)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Color(0xFF7F1D1D)),
                  ),
                ),
                TextButton(
                  onPressed: _loadSummary,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _handleBack,
              )
            : null,
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Color(0xFF1A2A44),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Skeletonizer(
        enabled: _isLoading,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 780;
            final Widget summarySection = isWide
                ? Row(
                    children: <Widget>[
                      Expanded(
                        child: SummaryCard(
                          label: 'Total accidentes cargados',
                          value: accidentsSummary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          label: 'Total establecimientos registrados',
                          value: establishmentsSummary,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: <Widget>[
                      SummaryCard(
                        label: 'Total accidentes cargados',
                        value: accidentsSummary,
                      ),
                      const SizedBox(height: 12),
                      SummaryCard(
                        label: 'Total establecimientos registrados',
                        value: establishmentsSummary,
                      ),
                    ],
                  );

            final Widget cardsSection = isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: ActionCard(
                          title: 'Estadisticas de Accidentes',
                          subtitle: 'Consulta reportes y visualizaciones.',
                          icon: Icons.analytics_outlined,
                          onTap: () => context.push(AppRoutes.accidentsPath),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ActionCard(
                          title: 'Gestion de Establecimientos',
                          subtitle: 'Navega y administra informacion base.',
                          icon: Icons.storefront_outlined,
                          onTap: () =>
                              context.push(AppRoutes.establishmentsPath),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: <Widget>[
                      ActionCard(
                        title: 'Estadisticas de Accidentes',
                        subtitle: 'Consulta reportes y visualizaciones.',
                        icon: Icons.analytics_outlined,
                        onTap: () => context.push(AppRoutes.accidentsPath),
                      ),
                      const SizedBox(height: 14),
                      ActionCard(
                        title: 'Gestion de Establecimientos',
                        subtitle: 'Navega y administra informacion base.',
                        icon: Icons.storefront_outlined,
                        onTap: () => context.push(AppRoutes.establishmentsPath),
                      ),
                    ],
                  );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      errorBanner,
                      const Text(
                        'Resumen del sistema',
                        style: TextStyle(
                          color: Color(0xFF1A2A44),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      summarySection,
                      const SizedBox(height: 22),
                      const Text(
                        'Accesos rapidos',
                        style: TextStyle(
                          color: Color(0xFF1A2A44),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      cardsSection,
                    ],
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
