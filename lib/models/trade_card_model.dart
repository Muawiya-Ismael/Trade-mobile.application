import 'package:trade_app/models/trade_items_model.dart';
import 'item_model.dart';

/// Enum to define the trade status
enum TradeStatus {
  success,
  pending,
  cancelled,
}

class TradeCardModel {
  final String profileImage;
  final String name;
  final String date;
  final bool isCreatedByCurrentUser;
  final TradeItemsModel tradeItems;
  final int mortgaged;
  final TradeStatus status; // 🆕 Status field

  TradeCardModel({
    required this.profileImage,
    required this.name,
    required this.date,
    required this.isCreatedByCurrentUser,
    required this.tradeItems,
    this.mortgaged = 0,
    required this.status,
  });

  static List<TradeCardModel> getTradeCardModel() {
    return [
      TradeCardModel(
        profileImage: 'assets/images/user1.jpg',
        name: 'John Doe',
        date: '2023-10-01',
        mortgaged: 1000,
        isCreatedByCurrentUser: true,
        status: TradeStatus.success,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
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
              name: 'Option Item 2',
              description: 'Description of Option Item 2',
              images: [
                'assets/images/item_images/book2.jpg',
                'assets/images/item_images/book4.jpg',
                'assets/images/item_images/book5.jpg',
              ],
            ),
            TradeItemModel(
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
              name: 'Participated Item 1',
              description: 'Description of Participated Item 1',
              images: [
                'assets/images/item_images/book1.jpg',
                'assets/images/item_images/book4.jpg',
                'assets/images/item_images/book5.jpg',
              ],
            ),
            TradeItemModel(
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
        profileImage: '',
        name: 'Ali Ahmed',
        date: '2025-05-19',
        isCreatedByCurrentUser: false,
        status: TradeStatus.pending,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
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
              name: 'Option Item 3',
              description: 'Description of Option Item 3',
              images: [
                'assets/images/item_images/book3.jpg',
                'assets/images/item_images/book1.jpg',
              ],
            ),
            TradeItemModel(
              name: 'Option Item 1',
              description: 'Description of Option Item 1',
              images: ['assets/images/item_images/book1.jpg'],
            ),
          ],
        ),
      ),
      TradeCardModel(
        profileImage: 'assets/images/user.png',
        name: 'Ali Ahmed',
        date: '2025-05-19',
        isCreatedByCurrentUser: false,
        status: TradeStatus.cancelled,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            name: 'Main Item 5',
            description: 'Description of Main Item 5',
            images: ['assets/images/item_images/book5.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              name: 'Option Item 6',
              description: 'Description of Option Item 6',
              images: ['assets/images/item_images/book6.jpg'],
            ),
            TradeItemModel(
              name: 'Option Item 1',
              description: 'Description of Option Item 1',
              images: ['assets/images/item_images/book1.jpg'],
            ),
          ],
        ),
      ),
      TradeCardModel(
        profileImage: 'assets/images/user.png',
        name: 'May You',
        date: '2022-02-12',
        isCreatedByCurrentUser: false,
        status: TradeStatus.success,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            name: 'Main Item 5',
            description: 'Description of Main Item 5',
            images: ['assets/images/item_images/book5.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              name: 'Option Item 6',
              description: 'Description of Option Item 6',
              images: [
                'assets/images/item_images/book6.jpg',
                'assets/images/item_images/book2.jpg',
                'assets/images/item_images/book3.jpg',
              ],
            ),
          ],
        ),
      ),
    ];
  }
}
