import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../core/constants/app_routes.dart';
import '../../widgets/dashboard/action_card.dart';
import '../../widgets/dashboard/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _mockLoad();
  }

  Future<void> _mockLoad() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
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
                    children: const <Widget>[
                      Expanded(
                        child: SummaryCard(
                          label: 'Total accidentes cargados',
                          value: '0',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          label: 'Total establecimientos',
                          value: '0',
                        ),
                      ),
                    ],
                  )
                : const Column(
                    children: <Widget>[
                      SummaryCard(
                        label: 'Total accidentes cargados',
                        value: '0',
                      ),
                      SizedBox(height: 12),
                      SummaryCard(
                        label: 'Total establecimientos',
                        value: '0',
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
                          onTap: () => context.push(AppRoutes.establishmentsPath),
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
                      const Text(
                        'Resumen temporal',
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