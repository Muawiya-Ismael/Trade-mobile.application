import 'package:json_annotation/json_annotation.dart';
import 'package:trade_app/models/trade_items_model.dart';
import 'item_model.dart';

part 'trade_card_model.g.dart';

@JsonEnum() // Add this for the enum
enum TradeStatus {
  @JsonValue('success')
  success,
  @JsonValue('pending')
  pending,
  @JsonValue('cancelled')
  cancelled,
}

@JsonSerializable() // Add this annotation
class TradeCardModel {
  final String id;
  final String uid;
  final String categoryId;
  final String profileImage;
  final String name;
  final String date;
  final TradeItemsModel tradeItems;
  final int mortgaged;
  final TradeStatus status; // Status field

  TradeCardModel({
    required this.id,
    required this.uid,
    required this.categoryId,
    required this.profileImage,
    required this.name,
    required this.date,
    required this.tradeItems,
    this.mortgaged = 0,
    required this.status,
  });

  factory TradeCardModel.fromJson(Map<String, dynamic> json) =>
      _$TradeCardModelFromJson(json);

  Map<String, dynamic> toJson() => _$TradeCardModelToJson(this);

  static List<TradeCardModel> getTradeCardModel() {
    return [
      TradeCardModel(
        id: '1',
        uid: '1',
        categoryId: '1',
        profileImage: 'assets/images/user1.jpg',
        name: 'John Doe',
        date: '2023-10-01',
        mortgaged: 1000,
        status: TradeStatus.success,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            uid: '1',
            name: 'Main Item 1',
            description: 'Description of Main Item 1',
            images: [
              'assets/images/item_images/book1.jpg',
              'assets/images/item_images/book2.jpg',
              'assets/images/item_images/book4.jpg',
              'assets/images/item_images/book5.jpg',
              'assets/images/item_images/book6.jpg',
            ],
          ),
          optionItems: [
            TradeItemModel(
              uid: '1',
              name: 'Option Item 2',
              description: 'Description of Option Item 2',
              images: [
                'assets/images/item_images/book2.jpg',
                'assets/images/item_images/book4.jpg',
                'assets/images/item_images/book5.jpg',
              ],
            ),
            TradeItemModel(
              uid: '1',
              name: 'Option Item 3',
              description: 'Description of Option Item 3',
              images: [
                'assets/images/item_images/book3.jpg',
                'assets/images/item_images/book1.jpg',
              ],
            ),
          ],
          participatedItems: [
            TradeItemModel(
              uid: '1',
              name: 'Participated Item 1',
              description: 'Description of Participated Item 1',
              images: [
                'assets/images/item_images/book1.jpg',
                'assets/images/item_images/book4.jpg',
                'assets/images/item_images/book5.jpg',
              ],
            ),
            TradeItemModel(
              uid: '1',
              name: 'Participated Item 2',
              description: 'Description of Participated Item 2',
              images: [
                'assets/images/item_images/book2.jpg',
                'assets/images/item_images/book4.jpg',
                'assets/images/item_images/book5.jpg',
              ],
            ),
          ],
        ),
      ),
      TradeCardModel(
        id: '2',
        uid: '2',
        categoryId: '2',
        profileImage: '',
        name: 'Ali Ahmed',
        date: '2025-05-19',
        status: TradeStatus.pending,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            uid: '2',
            name: 'Main Item 4',
            description: 'Description of Main Item 4',
            images: [
              'assets/images/item_images/book4.jpg',
              'assets/images/item_images/book4.jpg',
              'assets/images/item_images/book5.jpg',
            ],
          ),
          optionItems: [
            TradeItemModel(
              uid: '2',
              name: 'Option Item 3',
              description: 'Description of Option Item 3',
              images: [
                'assets/images/item_images/book3.jpg',
                'assets/images/item_images/book1.jpg',
              ],
            ),
            TradeItemModel(
              uid: '2',
              name: 'Option Item 1',
              description: 'Description of Option Item 1',
              images: ['assets/images/item_images/book1.jpg'],
            ),
          ], participatedItems: [],
        ),
      ),
      TradeCardModel(
        id: '3',
        uid: '3',
        categoryId: '3',
        profileImage: 'assets/images/user.png',
        name: 'Ali Ahmed',
        date: '2025-05-19',
        status: TradeStatus.cancelled,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            uid: '3',
            name: 'Main Item 5',
            description: 'Description of Main Item 5',
            images: ['assets/images/item_images/book5.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              uid: '3',
              name: 'Option Item 6',
              description: 'Description of Option Item 6',
              images: ['assets/images/item_images/book6.jpg'],
            ),
            TradeItemModel(
              uid: '3',
              name: 'Option Item 1',
              description: 'Description of Option Item 1',
              images: ['assets/images/item_images/book1.jpg'],
            ),
          ], participatedItems: [],
        ),
      ),
      TradeCardModel(
        id: '4',
        uid: '4',
        categoryId: '4',
        profileImage: 'assets/images/user.png',
        name: 'May You',
        date: '2022-02-12',
        status: TradeStatus.success,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            uid: '4',
            name: 'Main Item 5',
            description: 'Description of Main Item 5',
            images: ['assets/images/item_images/book5.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              uid: '4',
              name: 'Option Item 6',
              description: 'Description of Option Item 6',
              images: [
                'assets/images/item_images/book6.jpg',
                'assets/images/item_images/book2.jpg',
                'assets/images/item_images/book3.jpg',
              ],
            ),
          ], participatedItems: [],
        ),
      ),
    ];
  }
}
