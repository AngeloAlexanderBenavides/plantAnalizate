import 'package:flutter/material.dart';

// Colores del tema
final Color darkGreen = Color(0xFF0F3D3E);
final Color softWhite = Color(0xFFF8F9FA);
final Color accentOrange = Color(0xFFFFA726);

class PotatoWikiModern extends StatefulWidget {
  @override
  _PotatoWikiModernState createState() => _PotatoWikiModernState();
}

class _PotatoWikiModernState extends State<PotatoWikiModern> {
  // Datos de ejemplo
  final List<PotatoVariety> potatoes = [
    PotatoVariety(
      "Superchola", "Semidura", "Sopas", "5-6 meses",
      "https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/Patates.jpg/640px-Patates.jpg", 
      "Piel rojiza y pulpa amarilla. Resistente y deliciosa.",
      "Ideal para locros y puré."
    ),
    PotatoVariety(
      "Única", "Fritura", "Chips", "4 meses",
      "https://upload.wikimedia.org/wikipedia/commons/thumb/3/33/Potato_and_cross_section.jpg/640px-Potato_and_cross_section.jpg",
      "Variedad moderna resistente a climas fuertes.",
      "Perfecta para bastones fritos."
    ),
    PotatoVariety(
      "Capiro", "Industrial", "Snacks", "5 meses",
      "https://upload.wikimedia.org/wikipedia/commons/thumb/b/b9/Russet_potato_cultivar_with_sprouts.jpg/640px-Russet_potato_cultivar_with_sprouts.jpg",
      "Redonda y uniforme, la favorita de las fábricas.",
      "Uso exclusivo para chips."
    ),
    PotatoVariety(
      "Pastusa", "Blanda", "Guisos", "6 meses",
      "https://upload.wikimedia.org/wikipedia/commons/thumb/c/cc/Potatoes.jpg/640px-Potatoes.jpg",
      "Tradicional de gran sabor y textura harinosa.",
      "Caldos espesos."
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: softWhite,
        elevation: 0,
        title: Text("Enciclopedia Papa", style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold, fontSize: 24)),
        leading: BackButton(color: darkGreen),
        actions: [
          IconButton(icon: Icon(Icons.search, color: darkGreen, size: 28), onPressed: () {})
        ],
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(), // Rebote suave al scrollear
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Guía Rápida", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[700])),
              SizedBox(height: 15),
              // Carrusel de Tips
              _buildTipsSection(), 
              
              SizedBox(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Variedades", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkGreen)),
                  Icon(Icons.filter_list, color: accentOrange),
                ],
              ),
              SizedBox(height: 20),

              // GRID ANIMADO
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: potatoes.length,
                itemBuilder: (context, index) {
                  // Widget personalizado para animar la entrada
                  return FadeInUp(
                    delay: index * 100, // Cada tarjeta tarda un poco más en salir
                    child: PotatoCard(papa: potatoes[index]),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipsSection() {
     return Container(
       height: 100,
       child: ListView(
         scrollDirection: Axis.horizontal,
         children: [
           _miniTip(Icons.water_drop, "Riego Controlado"),
           _miniTip(Icons.wb_sunny, "Mucha Luz"),
           _miniTip(Icons.bug_report, "Cuidado Plagas"),
         ],
       ),
     );
  }
  
  Widget _miniTip(IconData icon, String text) {
    return Container(
      width: 100, margin: EdgeInsets.only(right: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: accentOrange), SizedBox(height:5), Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))
      ]),
    );
  }
}

// MODELO
class PotatoVariety {
  final String name, type, use, time, img, desc, culinary;
  PotatoVariety(this.name, this.type, this.use, this.time, this.img, this.desc, this.culinary);
}

class PotatoCard extends StatelessWidget {
  final PotatoVariety papa;

  const PotatoCard({required this.papa});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navegación fluida
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => PotatoDetailModern(papa: papa),
            transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, 5))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // IMAGEN CON HERO ANIMATION
            Expanded(
              flex: 3,
              child: Hero(
                tag: papa.name, // ESTO ES LA CLAVE PARA LA ANIMACIÓN
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                    image: DecorationImage(
                      image: NetworkImage(papa.img),
                      fit: BoxFit.cover,
                    ),
                  ),
                  // Gradiente sutil para que el borde no sea tan duro
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.1)],
                      ),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                    ),
                  ),
                ),
              ),
            ),
            
            // INFO DE LA TARJETA
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(papa.name, 
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: darkGreen)),
                    SizedBox(height: 4),
                    Text(papa.use.toUpperCase(), 
                      style: TextStyle(color: accentOrange, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                    Spacer(),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                        SizedBox(width: 4),
                        Text(papa.time, style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PotatoDetailModern extends StatelessWidget {
  final PotatoVariety papa;

  const PotatoDetailModern({required this.papa});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // IMAGEN DE FONDO (Ocupa toda la pantalla al inicio)
          Positioned.fill(
            child: Hero(
              tag: papa.name, // Conecta con la tarjeta anterior
              child: Image.network(papa.img, fit: BoxFit.cover),
            ),
          ),
          
          // BOTÓN ATRÁS FLOTANTE
          Positioned(
            top: 50, left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.9),
              child: BackButton(color: darkGreen),
            ),
          ),

          // PANEL DE INFORMACIÓN DESLIZABLE (DraggableScrollableSheet)
          DraggableScrollableSheet(
            initialChildSize: 0.55, // Empieza ocupando el 55% de la pantalla
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -5))],
                ),
                padding: EdgeInsets.symmetric(horizontal: 25),
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.only(top: 20),
                  children: [
                    Center(
                      child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                    ),
                    SizedBox(height: 25),
                    
                    // TÍTULO Y BADGES
                    Text(papa.name, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: darkGreen)),
                    SizedBox(height: 15),
                    Row(
                      children: [
                        _buildBadge(papa.type, Colors.green),
                        SizedBox(width: 10),
                        _buildBadge("Ciclo: ${papa.time}", Colors.orange),
                      ],
                    ),
                    
                    SizedBox(height: 30),
                    
                    // CONTENIDO ANIMADO
                    _buildAnimatedSection(1, "Descripción", papa.desc),
                    _buildAnimatedSection(2, "Usos Culinarios", papa.culinary),
                    
                    SizedBox(height: 50), // Espacio final
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3))
      ),
      child: Text(text, style: TextStyle(color: color.withOpacity(0.8), fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildAnimatedSection(int delay, String title, String content) {
    return FadeInUp(
      delay: delay * 200, // Retardo para efecto cascada
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          SizedBox(height: 8),
          Text(content, style: TextStyle(fontSize: 16, color: Colors.grey[600], height: 1.6)),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

class FadeInUp extends StatefulWidget {
  final Widget child;
  final int delay;

  const FadeInUp({required this.child, this.delay = 0});

  @override
  _FadeInUpState createState() => _FadeInUpState();
}

class _FadeInUpState extends State<FadeInUp> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _translate;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 500));
    _opacity = Tween<double>(begin: 0, end: 1).animate(_controller);
    _translate = Tween<Offset>(begin: Offset(0, 0.2), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _translate, child: widget.child),
    );
  }
}
