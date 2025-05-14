import 'package:trade_app/models/trade_items_model.dart';

import 'item_model.dart';

class TradeCardModel {
  final String profileImage;
  final String name;
  final String date;
  final bool isCreatedByCurrentUser;
  final TradeItemsModel tradeItems;
  final int mortgaged;


  TradeCardModel({
    required this.profileImage,
    required this.name,
    required this.date,
    required this.isCreatedByCurrentUser,
    required this.tradeItems,
    this.mortgaged = 0,
  });

    static List<TradeCardModel> getTradeCardModel(){
    return [
      TradeCardModel(
        profileImage: 'assets/images/user1.jpg',
        name: 'John Doe',
        date: '2023-10-01',
        mortgaged: 1000,
        isCreatedByCurrentUser: true,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            name: 'Main Item 1',
            description: 'Description of Main Item 1 Description of Main Item 1',
            images: ['assets/images/item_images/book1.jpg','assets/images/item_images/book2.jpg','assets/images/item_images/book4.jpg','assets/images/item_images/book5.jpg','assets/images/item_images/book6.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              name: 'Option Item 2',
              description: 'Description of Option Item 2',
              images: ['assets/images/item_images/book2.jpg','assets/images/item_images/book4.jpg','assets/images/item_images/book5.jpg'],
            ),
            TradeItemModel(
              name: 'Option Item 3',
              description: 'Description of Option Item 3',
              images: ['assets/images/item_images/book3.jpg','assets/images/item_images/book1.jpg'],
            ),
          ],
          participatedItems: [
            TradeItemModel(
              name: 'Participated Item 1',
              description: 'Description of Participated Item 1',
              images: ['assets/images/item_images/book1.jpg','assets/images/item_images/book4.jpg','assets/images/item_images/book5.jpg'],
            ),
            TradeItemModel(
              name: 'Participated Item 2',
              description: 'Description of Participated Item 2',
              images: ['assets/images/item_images/book2.jpg','assets/images/item_images/book4.jpg','assets/images/item_images/book5.jpg'],
            ),
          ]
        ),
      ),

      TradeCardModel(
        profileImage: '',
        name: 'ali ahmed',
        date: '2025-05-19',
        isCreatedByCurrentUser: false,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            name: 'Main Item 4',
            description: 'Description of Main Item 4 DeDescription of Main Item 4 Description of Main Item 4scription of Main Item 4Description of Main Item 4 Description of Main Item 4Description of Main Item 4 Description of Main Item 4Description of Main Item 4 Description of Main Item 4Description of Main Item 4 Description of Main Item 4',
            images: ['assets/images/item_images/book4.jpg','assets/images/item_images/book4.jpg','assets/images/item_images/book5.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              name: 'Option Item 3',
              description: 'Description of Option Item 3 ,Description of Option Item 3wfdsc',
              images: ['assets/images/item_images/book3.jpg','assets/images/item_images/book1.jpg'],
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
        name: 'ali ahmed',
        date: '2025-05-19',
        isCreatedByCurrentUser: false,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            name: 'Main Item 5',
            description: 'Description of Main Item 5 Description of Main Item 5',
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
        name: 'may you',
        date: '2022-02-12',
        isCreatedByCurrentUser: false,
        tradeItems: TradeItemsModel(
          mainItem: TradeItemModel(
            name: 'Main Item 5',
            description: 'Description of Main Item 5 Description of Main Item 5',
            images: ['assets/images/item_images/book5.jpg'],
          ),
          optionItems: [
            TradeItemModel(
              name: 'Option Item 6',
              description: 'Description of Option Item 6',
              images: ['assets/images/item_images/book6.jpg','assets/images/item_images/book2.jpg''assets/images/item_images/book3.jpg'],
            ),
          ],
        ),
      ),
    ];
  }
}