import 'package:flutter/material.dart';
import 'package:shopping_app/widgets/support_widget.dart';

class ProductDetail extends StatefulWidget {
  const ProductDetail({super.key});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFfef5f1),
      body: Container(
        margin: EdgeInsets.only(top: 50),
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children : [GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(
                  margin: EdgeInsets.only(left: 10),
                  padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(30)
                    ),
                    child: Icon(Icons.arrow_back_ios)),
              ),
        ],
            ),
            Center(child: Image.asset('images/headphone1.png',height: 300,width: 300,)),
            Expanded(
              child: Container(
                padding: EdgeInsets.only(top: 20,left: 20,right: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                width: MediaQuery.of(context).size.width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Headphone',style: AppWidget.boldTextFeildStyle(),),
                        Text('\$300',
                          style: TextStyle(
                              color: Color(0xFFfd6f3e),
                              fontSize: 23,fontWeight: FontWeight.w500),)
                      ],
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Text('Details',style: AppWidget.semiboldTextFeildStyle(),),
                    SizedBox(height: 10,),
                    Text('The Product is very good, It have a 1 waranty, Thease headphonts are too good like you can a person whow is listen slowly,'),
                    SizedBox(
                      height: 90,
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Color(0xFFfd6f3e),
                      ),
                      width: MediaQuery.of(context).size.width,
                      child: Center(child: Text('Buy Now',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 20),)),
                    )
                  ],
                ),
              ),
            )
            
          ],
        ),
      ),
    );
  }
}
