class Room {
  final String id;
  final String name;
  final double price;
  final int capacity;
  final String imageUrl;
  final String description;

  Room({
    required this.id,
    required this.name,
    required this.price,
    required this.capacity,
    required this.imageUrl,
    required this.description,
  });

  factory Room.fromJson(Map<String, dynamic> json) => Room(
    id: json['id'],
    name: json['name'],
    price: (json['price'] as num).toDouble(),
    capacity: json['capacity'],
    imageUrl: json['imageUrl'],
    description: json['description'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'capacity': capacity,
    'imageUrl': imageUrl,
    'description': description,
  };
}
