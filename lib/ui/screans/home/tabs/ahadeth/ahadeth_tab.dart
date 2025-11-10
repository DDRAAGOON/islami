import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart' show CarouselSlider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:islami/ui/screans/hadeth_details/hadeth_details.dart';
import 'package:islami/ui/utils/app_assets.dart';
import 'package:islami/ui/utils/app_text_styles.dart';

class Hadeth {
  String title;
  String content;
  Hadeth(this.title, this.content);
}

class AhadethTab extends StatefulWidget {
  const AhadethTab({super.key});

  @override
  State<AhadethTab> createState() => _AhadethTabState();
}

class _AhadethTabState extends State<AhadethTab> {
  List<Hadeth> ahadeth = [];

  @override
  void initState() {
    super.initState();
    readAhadethFile();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.ahadethBackground),
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 20), // مساحة من أعلى
          // تحديد حجم الصورة عشان ميحصلش overflow
          SizedBox(
            height: 80, // ارتفاع محدد للوجو
            child: Image.asset(
              AppAssets.islamiLogo,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: 20),
          // استخدام Flexible بدلاً من Expanded مع تحديد constraints
          if (ahadeth.isNotEmpty)
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SizedBox(
                    height: constraints.maxHeight,
                    child: CarouselSlider.builder(
                      itemCount: ahadeth.length,
                      options: CarouselOptions(
                        initialPage: 0,
                        enableInfiniteScroll: true,
                        reverse: false,
                        autoPlay: false,
                        enlargeCenterPage: true,
                        height: constraints.maxHeight - 40, // ترك مساحة للحواف
                        scrollDirection: Axis.horizontal,
                        enlargeFactor: .1,
                        viewportFraction: 0.8, // تحديد عرض العنصر
                      ),
                      itemBuilder: (BuildContext context, int itemIndex, int pageViewIndex) {
                        return buildHadethWidget(itemIndex);
                      },
                    ),
                  );
                },
              ),
            ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildHadethWidget(int itemIndex) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          HadethDetails.routename,
          arguments: ahadeth[itemIndex],
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8), // مساحة بين العناصر
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.hadethBg),
            fit: BoxFit.fill, // ضمان امتلاء الصورة للحاوي
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // استخدام أقل مساحة ممكنة
          children: [
            SizedBox(height: 16),
            // تحديد مساحة للعنوان مع حماية من overflow
            Container(
              constraints: BoxConstraints(maxHeight: 60), // حد أقصى للارتفاع
              child: Text(
                ahadeth[itemIndex].title,
                style: AppTextStyel.blackBold24,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis, // قطع النص إذا كان طويل
                maxLines: 2, // حد أقصى سطرين
              ),
            ),
            SizedBox(height: 16),
            // باقي المساحة للمحتوى مع ضمان عدم overflow
            Expanded(
              child: Container(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(), // حركة أفضل للتمرير
                  child: Column(
                    children: [
                      Text(
                        ahadeth[itemIndex].content,
                        style: AppTextStyel.blackBold16,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20), // مساحة في النهاية
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void readAhadethFile() async {
    try {
      String ahadethFile = await rootBundle.loadString(
        "assets/files/ahadeth.txt",
      );
      // تجربة أنواع مختلفة من الفواصل
      List<String> ahadethList = ahadethFile.split("#");

      for (int i = 0; i < ahadethList.length; i++) {
        String hadeth = ahadethList[i].trim();
        if (hadeth.isEmpty) continue;

        List<String> hadethLines = hadeth.split("\n");
        if (hadethLines.isNotEmpty) {
          String title = hadethLines.removeAt(0).trim();
          String content = hadethLines.join("\n").trim();

          if (title.isNotEmpty && content.isNotEmpty) {
            ahadeth.add(Hadeth(title, content));
          }
        }
      }

      if (mounted) {
        setState(() {});
        print('تم قراءة ${ahadeth.length} حديث');
      }
    } catch (e) {
      print('خطأ في قراءة ملف الأحاديث: $e');
      // يمكن إضافة معالجة أفضل للخطأ هنا
    }
  }
}
