import 'package:flutter/material.dart';

import 'inline_adaptive_banner.dart';

void main() => runApp(const BannerDemoApp());

class BannerDemoApp extends StatelessWidget {
  const BannerDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Banner adaptable intercalado',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00665E)),
      ),
      home: const _DemoPage(),
    );
  }
}

class _DemoPage extends StatelessWidget {
  const _DemoPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Demo de AdMob')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Banner adaptable intercalado de Diego',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Desliza para ver cómo se desplaza el anuncio con la lista.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  const _Activity(
                    icon: Icons.cloud_outlined,
                    title: 'Servicios en la nube',
                  ),
                  const _Activity(
                    icon: Icons.phone_android,
                    title: 'Aplicaciones móviles',
                  ),
                  const SizedBox(height: 8),
                  const InlineAdaptiveBanner(),
                  const SizedBox(height: 16),
                  const _Activity(icon: Icons.sync, title: 'Sincronización'),
                  const _Activity(
                    icon: Icons.storage_outlined,
                    title: 'Almacenamiento',
                  ),
                  const _Activity(
                    icon: Icons.api_outlined,
                    title: 'Consumo de API',
                  ),
                  const _Activity(
                    icon: Icons.lock_outline,
                    title: 'Autenticación',
                  ),
                  const _Activity(
                    icon: Icons.notifications_outlined,
                    title: 'Notificaciones',
                  ),
                  const _Activity(
                    icon: Icons.check_circle_outline,
                    title: 'Pruebas en Android',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Icon(icon, size: 20),
        ),
        title: Text(title),
      ),
    );
  }
}
