import 'package:flutter/material.dart';
import 'package:trade_app/pages/trade_item_details_page.dart';
import '../models/item_model.dart';
import '../widgets/trade_card/trade_card.dart';
import '../widgets/trade_card/trade_item_list.dart';

class TradeItemsOptionsPage extends StatelessWidget {
  final List<TradeItemModel> items;

  const TradeItemsOptionsPage({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trade Items Options"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child:OrientationBuilder(
            builder: (context, orientation){
             if(orientation == Orientation.landscape){
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // Two items per row
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return TradeItemList(
                      item: items[index],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemDetailsPage(item: items[index]),
                          ),
                        );
                      },
                    );
                  },
                );
             }
             return ListView.builder(
               padding: const EdgeInsets.all(16),
               itemCount: items.length,
               itemBuilder: (context, index) {
                 final item = items[index];
                 return TradeItemList(
                   item: item,
                   onTap: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (_) => ItemDetailsPage(item: item),
                       ),
                     );
                   },
                 );
               },
             );
            }
        )
      ),
    );
  }
}
/*
ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: items.length,
itemBuilder: (context, index) {
final item = items[index];
return TradeItemList(
item: item,
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => ItemDetailsPage(item: item),
),
);
},
);
},
),*/
