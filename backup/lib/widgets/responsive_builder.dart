import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A widget that builds different layouts based on screen size
class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveBuilder({
    Key? key,
    required this.mobile,
    this.tablet,
    this.desktop,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (AppTheme.isDesktop(context) && desktop != null) {
      return desktop!;
    } else if (AppTheme.isTablet(context) && tablet != null) {
      return tablet!;
    } else {
      return mobile;
    }
  }
}

/// A widget that builds a responsive grid layout
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;

  const ResponsiveGrid({
    Key? key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int columns;

    if (AppTheme.isDesktop(context)) {
      columns = desktopColumns;
    } else if (AppTheme.isTablet(context)) {
      columns = tabletColumns;
    } else {
      columns = mobileColumns;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: spacing,
        mainAxisSpacing: runSpacing,
        childAspectRatio: 3 / 2,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// A responsive scaffold that adjusts padding based on screen size
class ResponsiveScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final bool automaticallyImplyLeading;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget? bottom;
  final Widget? leading;

  const ResponsiveScaffold({
    Key? key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.drawer,
    this.automaticallyImplyLeading = true,
    this.bottomNavigationBar,
    this.bottom,
    this.leading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        automaticallyImplyLeading: automaticallyImplyLeading,
        bottom: bottom,
        leading: leading,
      ),
      body: SafeArea(
        child: Padding(
          padding: AppTheme.getResponsivePadding(context),
          child: body,
        ),
      ),
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

/// A widget that displays different content based on screen size with a side menu on larger screens
class AdaptiveLayout extends StatelessWidget {
  final Widget sideMenu;
  final Widget content;
  final String title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const AdaptiveLayout({
    Key? key,
    required this.sideMenu,
    required this.content,
    required this.title,
    this.actions,
    this.floatingActionButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      // On mobile, show a drawer
      mobile: ResponsiveScaffold(
        title: title,
        body: content,
        drawer: Drawer(child: sideMenu),
        actions: actions,
        floatingActionButton: floatingActionButton,
      ),
      // On tablet and desktop, show a side menu
      desktop: Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Side menu - 1/5 of screen width on tablet, 1/6 on desktop
              SizedBox(
                width:
                    AppTheme.isDesktop(context)
                        ? MediaQuery.of(context).size.width / 6
                        : MediaQuery.of(context).size.width / 5,
                child: sideMenu,
              ),
              // Content - takes remaining space
              Expanded(
                child: Padding(
                  padding: AppTheme.getResponsivePadding(context),
                  child: content,
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
