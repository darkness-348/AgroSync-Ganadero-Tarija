import 'package:material_ui/material_ui.dart';

import '../../data/services/autenticacion_local_service.dart';
import '../../domain/entities/usuario_sesion.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onAutenticado,
    this.authService = const AutenticacionLocalService(),
  });

  final ValueChanged<UsuarioSesion> onAutenticado;
  final AutenticacionLocalService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correoCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _ocultarPassword = true;
  String? _mensajeError;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _iniciarSesion() {
    final usuario = widget.authService.autenticar(
      correo: _correoCtrl.text,
      password: _passwordCtrl.text,
    );
    if (usuario == null) {
      setState(() {
        _mensajeError =
            'Credenciales incorrectas. Verifica correo y contraseña.';
      });
      return;
    }
    setState(() => _mensajeError = null);
    widget.onAutenticado(usuario);
  }

  void _rellenarCuenta(String correo, String password) {
    setState(() {
      _correoCtrl.text = correo;
      _passwordCtrl.text = password;
      _mensajeError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card.outlined(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: esquema.primary,
                            foregroundColor: esquema.onPrimary,
                            child: const Icon(Icons.agriculture_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AgroSync Ganadero Tarija',
                                  style: tema.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Acceso seguro Offline-First con control de roles',
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: esquema.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (_mensajeError != null) ...[
                        Container(
                          key: const Key('banner_error_login'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFDC2626)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lock_outline,
                                color: Color(0xFFB91C1C),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _mensajeError!,
                                  style: const TextStyle(
                                    color: Color(0xFF7F1D1D),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextField(
                        key: const Key('campo_login_correo'),
                        controller: _correoCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo institucional / finca',
                          hintText: 'admin@agrosync.bo',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('campo_login_password'),
                        controller: _passwordCtrl,
                        obscureText: _ocultarPassword,
                        onSubmitted: (_) => _iniciarSesion(),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.key_outlined),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _ocultarPassword = !_ocultarPassword,
                            ),
                            icon: Icon(
                              _ocultarPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const Key('btn_iniciar_sesion'),
                        onPressed: _iniciarSesion,
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('Ingresar a AgroSync'),
                      ),
                      const SizedBox(height: 18),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(
                          'Cuentas de demostración (Roles)',
                          style: tema.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        children: [
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.admin_panel_settings_outlined,
                            ),
                            title: const Text('Administrador (acceso total)'),
                            subtitle: const Text('admin@agrosync.bo / admin123'),
                            trailing: OutlinedButton(
                              key: const Key('btn_demo_admin'),
                              onPressed: () => _rellenarCuenta(
                                'admin@agrosync.bo',
                                'admin123',
                              ),
                              child: const Text('Usar'),
                            ),
                          ),
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.badge_outlined),
                            title: const Text(
                              'Operario de Campo (sin borrar/exportar)',
                            ),
                            subtitle: const Text(
                              'operario@agrosync.bo / campo123',
                            ),
                            trailing: OutlinedButton(
                              key: const Key('btn_demo_operario'),
                              onPressed: () => _rellenarCuenta(
                                'operario@agrosync.bo',
                                'campo123',
                              ),
                              child: const Text('Usar'),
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
        ),
      ),
    );
  }
}

