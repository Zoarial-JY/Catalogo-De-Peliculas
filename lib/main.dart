import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_catalog_pi/widgets/app_footer.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de películas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/welcome',
      routes: {
        '/welcome': (_) => const WelcomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/catalog': (_) => const MovieCatalogScreen(),
        '/detail': (_) => const MovieDetailScreen(),
        '/admin': (_) => const AdminMoviesScreen(),
      },
    );
  }
}

//
// ------------- 1) PANTALLA DE INICIO (WELCOME) ----------------
//

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de películas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Bienvenido/a',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Inicia sesión o regístrate para ver el catálogo de películas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Iniciar sesión'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/register'),
                child: const Text('Registrarse'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}

//
// ------------- 2) PANTALLA DE LOGIN (CON FIREBASEAUTH) ----------------
//

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa correo y contraseña.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: pass,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/catalog');
    } on FirebaseAuthException catch (e) {
      String message = 'Error al iniciar sesión';
      if (e.code == 'user-not-found') {
        message = 'No existe un usuario con ese correo.';
      } else if (e.code == 'wrong-password') {
        message = 'Contraseña incorrecta.';
      } else if (e.message != null) {
        message = e.message!;
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ocurrió un error inesperado.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _login,
                child: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Entrar'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}

//
// ------------- 3) PANTALLA DE REGISTRO (CON FIREBASEAUTH) ----------------
//

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos.')),
      );
      return;
    }

    if (pass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario registrado correctamente.')),
      );
      Navigator.pushReplacementNamed(context, '/catalog');
    } on FirebaseAuthException catch (e) {
      String message = 'Error al registrarse';
      if (e.code == 'weak-password') {
        message = 'La contraseña es demasiado débil.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Ya existe una cuenta con ese correo.';
      } else if (e.message != null) {
        message = e.message!;
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ocurrió un error inesperado.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrarse')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmCtrl,
              decoration: const InputDecoration(
                labelText: 'Confirmar contraseña',
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _register,
                child: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Crear cuenta'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}

//
// ------------- 4) PANTALLA DE CATÁLOGO ----------------
//

class MovieCatalogScreen extends StatelessWidget {
  const MovieCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    const adminEmail = 'miadmin@correo.com'; // ← cámbialo por el tuyo
    final isAdmin = user?.email == adminEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de películas'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/catalog');
            },
            child: const Text(
              'Catálogo',
              style: TextStyle(color: Colors.white),
            ),
          ),
          if (isAdmin) // 👈 solo el admin ve este botón
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.pushNamed(context, '/admin');
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/welcome');
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('movies').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Si llega aquí, ya hay respuesta (aunque sea vacía)
          final movies = snapshot.data?.docs ?? [];

          if (movies.isEmpty) {
            return const Center(
              child: Text('No hay películas registradas en Firestore'),
            );
          }

          return ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              final data = movie.data() as Map<String, dynamic>;

              return ListTile(
                leading: SizedBox(
                  width: 50,
                  height: 70,
                  child:
                      data['imageUrl'] != null &&
                          data['imageUrl'].toString().isNotEmpty
                      ? Image.network(data['imageUrl'], fit: BoxFit.cover)
                      : const ColoredBox(color: Colors.grey),
                ),
                title: Text(data['title'] ?? 'Sin título'),
                subtitle: Text('${data['genre']} - ${data['year']}'),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/detail',
                    arguments: MovieDetailArgs(
                      title: data['title'],
                      year: data['year'],
                      director: data['director'],
                      genre: data['genre'],
                      synopsis: data['synopsis'],
                      imageUrl: data['imageUrl'],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}

//
// ------------- 5) PANTALLA DE DETALLE (ESQUELETO) ----------------
//

class MovieDetailArgs {
  final String title;
  final int year;
  final String director;
  final String genre;
  final String synopsis;
  final String imageUrl;

  MovieDetailArgs({
    required this.title,
    required this.year,
    required this.director,
    required this.genre,
    required this.synopsis,
    required this.imageUrl,
  });
}

class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as MovieDetailArgs?;

    return Scaffold(
      appBar: AppBar(title: Text(args?.title ?? 'Detalle de película')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: args == null
            ? const Center(child: Text('No se recibieron datos de la película'))
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SizedBox(
                        width: 130,
                        height: 200,
                        child: args.imageUrl.isNotEmpty
                            ? Image.network(
                                args.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  // Por si la URL falla
                                  return Container(
                                    color: Colors.grey.shade400,
                                    child: const Center(
                                      child: Text('Sin imagen'),
                                    ),
                                  );
                                },
                              )
                            : Container(
                                color: Colors.grey.shade400,
                                child: const Center(child: Text('Sin imagen')),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      args.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Año: ${args.year}'),
                    Text('Director: ${args.director}'),
                    Text('Género: ${args.genre}'),
                    const SizedBox(height: 12),
                    const Text(
                      'Sinopsis',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(args.synopsis),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}

//
// ------------- 6) PANTALLA DE ADMINISTRACIÓN (ESQUELETO) ----------------
//

class AdminMoviesScreen extends StatefulWidget {
  const AdminMoviesScreen({super.key});

  @override
  State<AdminMoviesScreen> createState() => _AdminMoviesScreenState();
}

class _AdminMoviesScreenState extends State<AdminMoviesScreen> {
  final titleCtrl = TextEditingController();
  final yearCtrl = TextEditingController();
  final directorCtrl = TextEditingController();
  final genreCtrl = TextEditingController();
  final synopsisCtrl = TextEditingController();
  final imageCtrl = TextEditingController();

  void _showEditDialog(
    BuildContext context,
    String movieId,
    Map<String, dynamic> data,
  ) {
    final editTitleCtrl = TextEditingController(text: data['title']);
    final editYearCtrl = TextEditingController(text: data['year'].toString());
    final editDirectorCtrl = TextEditingController(text: data['director']);
    final editGenreCtrl = TextEditingController(text: data['genre']);
    final editSynopsisCtrl = TextEditingController(text: data['synopsis']);
    final editImageCtrl = TextEditingController(text: data['imageUrl']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar película'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: editTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Título'),
                ),
                TextField(
                  controller: editYearCtrl,
                  decoration: const InputDecoration(labelText: 'Año'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: editDirectorCtrl,
                  decoration: const InputDecoration(labelText: 'Director'),
                ),
                TextField(
                  controller: editGenreCtrl,
                  decoration: const InputDecoration(labelText: 'Género'),
                ),
                TextField(
                  controller: editSynopsisCtrl,
                  decoration: const InputDecoration(labelText: 'Sinopsis'),
                  maxLines: 2,
                ),
                TextField(
                  controller: editImageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'URL de la imagen',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('movies')
                    .doc(movieId)
                    .update({
                      'title': editTitleCtrl.text,
                      'year': int.tryParse(editYearCtrl.text) ?? 0,
                      'director': editDirectorCtrl.text,
                      'genre': editGenreCtrl.text,
                      'synopsis': editSynopsisCtrl.text,
                      'imageUrl': editImageCtrl.text,
                    });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Película actualizada')),
                );
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administrar películas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Alta de película',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: yearCtrl,
              decoration: const InputDecoration(labelText: 'Año'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: directorCtrl,
              decoration: const InputDecoration(labelText: 'Director'),
            ),
            TextField(
              controller: genreCtrl,
              decoration: const InputDecoration(labelText: 'Género'),
            ),
            TextField(
              controller: synopsisCtrl,
              decoration: const InputDecoration(labelText: 'Sinopsis'),
              maxLines: 2,
            ),
            TextField(
              controller: imageCtrl,
              decoration: const InputDecoration(labelText: 'URL de la imagen'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  await FirebaseFirestore.instance.collection('movies').add({
                    'title': titleCtrl.text,
                    'year': int.tryParse(yearCtrl.text) ?? 0,
                    'director': directorCtrl.text,
                    'genre': genreCtrl.text,
                    'synopsis': synopsisCtrl.text,
                    'imageUrl': imageCtrl.text,
                  });

                  // Limpiar campos
                  titleCtrl.clear();
                  yearCtrl.clear();
                  directorCtrl.clear();
                  genreCtrl.clear();
                  synopsisCtrl.clear();
                  imageCtrl.clear();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Película guardada correctamente'),
                    ),
                  );
                },
                child: const Text('Guardar película'),
              ),
            ),

            const Divider(height: 30),

            const Text(
              'Listado de películas (baja)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('movies')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final movies = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return ListTile(
                        title: Text(movie['title']),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                _showEditDialog(
                                  context,
                                  movie.id,
                                  movie.data() as Map<String, dynamic>,
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('movies')
                                    .doc(movie.id)
                                    .delete();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}
