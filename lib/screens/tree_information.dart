
import 'package:flutter/material.dart';

class TreeInformationPage extends StatelessWidget {
  const TreeInformationPage({super.key});

  static const green = Color(0xFF216B40);

  static const List<Map<String, String>> trees = [
    {
      'name': 'Meranti',
      'scientific': 'Shorea spp.',
      'habitat': 'Tropical Rainforests',
      'description':
          'Meranti refers to a group of tropical trees '
          'commonly found in Southeast Asian forests.',
      'benefits':
          'Supports forest biodiversity, stores carbon '
          'and provides habitats for wildlife.',
    },
    {
      'name': 'Mangrove',
      'scientific': 'Various mangrove species',
      'habitat': 'Coastal Areas and Estuaries',
      'description':
          'Mangroves are salt-tolerant trees that grow '
          'in coastal and intertidal environments.',
      'benefits':
          'Reduces coastal erosion, stores carbon '
          'and provides habitats for marine life.',
    },
    {
      'name': 'Angsana',
      'scientific': 'Pterocarpus indicus',
      'habitat': 'Tropical Areas',
      'description':
          'Angsana is a tropical tree commonly planted '
          'along roads and in urban green spaces.',
      'benefits':
          'Provides shade, supports urban biodiversity '
          'and helps reduce surrounding temperatures.',
    },
    {
      'name': 'Cengal',
      'scientific': 'Neobalanocarpus heimii',
      'habitat': 'Tropical Rainforests',
      'description':
          'Cengal is a native hardwood tree found '
          'in Peninsular Malaysia and nearby regions.',
      'benefits':
          'Supports forest ecosystems, stores carbon '
          'and contributes to native biodiversity.',
    },
    {
      'name': 'Other Trees',
      'scientific': 'Various species',
      'habitat': 'Depends on Species',
      'description':
          'Other suitable tree species can contribute '
          'to environmental conservation.',
      'benefits':
          'Provides wildlife habitats, supports soil '
          'health and improves green spaces.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tree Information'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // SDG 15 Banner
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: green,
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.eco,
                    color: Colors.white,
                    size: 65,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'SDG 15 - Life on Land',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Protect forests, conserve biodiversity '
                    'and promote sustainable ecosystems.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Explore Tree Species',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tap a tree species to learn more.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 16),

            // Tree Species List
            ...trees.map((tree) => treeCard(tree)),

            const SizedBox(height: 12),

            // Conservation Tips
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius:
                    BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: green,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Conservation Tips',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '• Choose suitable native tree species.\n'
                    '• Water and care for young trees.\n'
                    '• Protect existing forests.\n'
                    '• Avoid planting invasive species.\n'
                    '• Join community conservation activities.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Expandable Tree Information Card
  Widget treeCard(Map<String, String> tree) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        leading: const CircleAvatar(
          backgroundColor: green,
          child: Icon(
            Icons.park,
            color: Colors.white,
          ),
        ),
        title: Text(
          tree['name']!,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: green,
          ),
        ),
        subtitle: Text(
          tree['scientific']!,
          style: const TextStyle(
            fontStyle: FontStyle.italic,
          ),
        ),
        childrenPadding:
            const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          const Divider(),

          informationSection(
            Icons.location_on,
            'Habitat',
            tree['habitat']!,
          ),

          informationSection(
            Icons.info_outline,
            'Description',
            tree['description']!,
          ),

          informationSection(
            Icons.eco,
            'Environmental Benefits',
            tree['benefits']!,
          ),
        ],
      ),
    );
  }

  Widget informationSection(
    IconData icon,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: green,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: green,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
