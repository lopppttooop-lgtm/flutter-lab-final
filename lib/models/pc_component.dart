import 'package:flutter/material.dart';

enum ComponentCategory {
  cpu(apiCode: 1, label: 'CPU', icon: Icons.memory_rounded),
  gpu(apiCode: 2, label: 'GPU', icon: Icons.videogame_asset_outlined),
  ram(apiCode: 3, label: 'RAM', icon: Icons.developer_board_rounded),
  motherboard(apiCode: 4, label: 'Motherboard', icon: Icons.dns_outlined),
  storage(apiCode: 5, label: 'Storage', icon: Icons.storage_rounded);

  const ComponentCategory({
    required this.apiCode,
    required this.label,
    required this.icon,
  });

  final int apiCode;
  final String label;
  final IconData icon;

  static ComponentCategory? fromStorageName(String? value) {
    if (value == null || value.isEmpty || value == 'all') {
      return null;
    }
    for (final ComponentCategory category in ComponentCategory.values) {
      if (category.name == value) {
        return category;
      }
    }
    return null;
  }

  static ComponentCategory fromIdOrCode({
    String? categoryName,
    int? id,
  }) {
    final ComponentCategory? byName = fromStorageName(categoryName);
    if (byName != null) {
      return byName;
    }
    final int safeIndex =
        ((id ?? 1) - 1).abs() % ComponentCategory.values.length;
    return ComponentCategory.values[safeIndex];
  }
}

/// Domain model for a PC build part.
/// Converts cleanly to and from REST API JSON without leaking raw Maps into UI.
class PcComponent {
  const PcComponent({
    required this.id,
    required this.name,
    required this.specs,
    required this.category,
  });

  static const Map<int, ({String name, String specs})> _sampleCatalog =
      <int, ({String name, String specs})>{
    1: (
      name: 'Intel Core i7-13700F',
      specs: '16-Core (8P+8E), up to 5.2GHz, LGA1700, 65W Base TDP',
    ),
    2: (
      name: 'NVIDIA GeForce RTX 4070 Ti',
      specs: '12GB GDDR6X, 192-bit, DLSS 3 & Ray Tracing, PCIe 4.0',
    ),
    3: (
      name: 'Corsair Vengeance RGB 32GB DDR5',
      specs: '2x16GB, 6000MT/s, CL30, SK Hynix A-Die, XMP 3.0',
    ),
    4: (
      name: 'ASUS TUF Gaming B760-Plus WiFi',
      specs: 'LGA1700, ATX, DDR5 Support, PCIe 5.0 x16, Wi-Fi 6',
    ),
    5: (
      name: 'Samsung 990 PRO 2TB NVMe SSD',
      specs: 'PCIe 4.0 M.2 2280, Read 7450MB/s, Write 6900MB/s',
    ),
    6: (
      name: 'AMD Ryzen 7 7800X3D',
      specs: '8-Core 16-Thread, 96MB L3 3D V-Cache, AM5 Socket',
    ),
    7: (
      name: 'NVIDIA GeForce RTX 4080 Super',
      specs: '16GB GDDR6X, 256-bit, 4K Ultra Gaming, Triple-Fan',
    ),
    8: (
      name: 'Kingston FURY Beast 32GB DDR5',
      specs: '2x16GB, 6000MT/s, CL36, Dual Channel, Intel XMP 3.0',
    ),
    9: (
      name: 'MSI MAG B650 Tomahawk WiFi',
      specs: 'AM5 Socket, ATX, DDR5 Support, 3x M.2 Slots, Wi-Fi 6E',
    ),
    10: (
      name: 'WD Black SN850X 2TB NVMe SSD',
      specs: 'PCIe Gen4 M.2 2280, Read 7300MB/s, Game Mode 2.0',
    ),
    11: (
      name: 'Intel Core i5-14600K',
      specs: '14-Core (6P+8E), up to 5.3GHz, Unlocked LGA1700',
    ),
    12: (
      name: 'AMD Radeon RX 7900 XTX',
      specs: '24GB GDDR6, 384-bit, RDNA 3 Architecture, DisplayPort 2.1',
    ),
    13: (
      name: 'KLEVV FIT V 32GB DDR5',
      specs: '2x16GB, 6400MT/s, CL30, Low-Profile Aluminum Heatsink',
    ),
    14: (
      name: 'Gigabyte Z790 AORUS Elite AX',
      specs: 'LGA1700, ATX, 16+1+2 Power Phases, DDR5 & Wi-Fi 6E',
    ),
    15: (
      name: 'Crucial T500 1TB NVMe SSD',
      specs: 'PCIe 4.0 M.2 2280, Read 7300MB/s, 232-Layer TLC NAND',
    ),
  };

  final int id;
  final String name;
  final String specs;
  final ComponentCategory category;

  factory PcComponent.fromJson(Map<String, dynamic> json) {
    final int parsedId = (json['id'] as num?)?.toInt() ?? 0;
    final String? rawCategory = json['category'] as String?;
    final ({String name, String specs})? catalogEntry =
        rawCategory == null ? _sampleCatalog[parsedId] : null;

    return PcComponent(
      id: parsedId,
      name: catalogEntry?.name ??
          (json['title'] as String?)?.trim() ??
          'Unnamed Component',
      specs: catalogEntry?.specs ??
          (json['body'] as String?)?.trim() ??
          'No specifications provided.',
      category: ComponentCategory.fromIdOrCode(
        categoryName: rawCategory,
        id: parsedId,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': name,
      'body': specs,
      'userId': category.apiCode,
      'category': category.name,
    };
  }

  PcComponent copyWith({
    int? id,
    String? name,
    String? specs,
    ComponentCategory? category,
  }) {
    return PcComponent(
      id: id ?? this.id,
      name: name ?? this.name,
      specs: specs ?? this.specs,
      category: category ?? this.category,
    );
  }
}