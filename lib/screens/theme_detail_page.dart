import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:calendrier_autonomie/models/season_task.dart';
import 'package:calendrier_autonomie/models/recipe.dart';
import 'package:calendrier_autonomie/utils/category_visuals.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class ThemeDetailPage extends StatefulWidget {
  final SeasonTask task;

  const ThemeDetailPage({super.key, required this.task});

  @override
  _ThemeDetailPageState createState() => _ThemeDetailPageState();
}

class _ThemeDetailPageState extends State<ThemeDetailPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final tabCount = 1 + widget.task.recipes.length;
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seasonalTheme = seasonalThemes[getSeason(DateTime.now())]!;
    final imagePath = getImagePathForCategory(widget.task.category);

    final tabs = <Widget>[const Tab(text: 'DESCRIPTION')];
    tabs.addAll(widget.task.recipes.map((Recipe recipe) => Tab(text: recipe.title.toUpperCase())).toList());

    final tabViews = <Widget>[
      SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Text(widget.task.description, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
      )
    ];
    tabViews.addAll(widget.task.recipes.map((Recipe recipe) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Text(recipe.content, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
      );
    }).toList());

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: 250.0,
              floating: false,
              pinned: true,
              stretch: true,
              backgroundColor: seasonalTheme.primaryColor,
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: true,
                titlePadding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 12.0),
                title: Text(widget.task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white, fontFamily: 'Georgia', shadows: [Shadow(blurRadius: 10.0)])),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(imagePath, fit: BoxFit.cover, errorBuilder: (c, o, s) => Container(color: Colors.grey.shade400)),
                    const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.center, colors: <Color>[Color(0x80000000), Color(0x00000000)]))),
                  ],
                ),
              ),
              bottom: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: Colors.white,
                indicatorWeight: 3.0,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Georgia'),
                tabs: tabs,
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: tabViews,
        ),
      ),
    );
  }
}
