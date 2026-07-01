import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/widgets/error_dialog.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/add_meal_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/food_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/recent_meal_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/default_results_widget.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/meal_search_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/no_results_widget.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/meal_item_card.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/products_bloc.dart';
import 'package:opennutritracker/features/edit_meal/presentation/edit_meal_screen.dart';
import 'package:opennutritracker/features/scanner/scanner_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<String> _searchStringListener = ValueNotifier('');

  late AddMealType _mealType;
  late DateTime _day;

  late ProductsBloc _productsBloc;
  late FoodBloc _foodBloc;
  late RecentMealBloc _recentMealBloc;

  late TabController _tabController;

  @override
  void initState() {
    _productsBloc = locator<ProductsBloc>();
    _foodBloc = locator<FoodBloc>();
    _recentMealBloc = locator<RecentMealBloc>();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      // Update search results when tab changes
      _onSearchSubmit(_searchStringListener.value);
    });

    // Initialize recent meals loading
    _recentMealBloc.add(const LoadRecentMealEvent(searchString: ""));

    super.initState();
  }

  @override
  void didChangeDependencies() {
    final args =
        ModalRoute.of(context)?.settings.arguments as AddMealScreenArguments;
    _mealType = args.mealType;
    _day = args.day;
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;

    return Scaffold(
        backgroundColor: bgColor,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(100),
          child: AppBar(
            toolbarHeight: 100,
            backgroundColor: bgColor,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(top: 0, left: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: textColor,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            title: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(
                'Log Food',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),
            centerTitle: true,
          ),
        ),
        body: Column(
          children: [
            context.responsive.heightBox(20, min: 16, max: 23),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  MealSearchBar(
                    searchStringListener: _searchStringListener,
                    onSearchSubmit: _onSearchSubmit,
                    onBarcodePressed: _onBarcodeIconPressed,
                  ),
                  const SizedBox(height: 16.0),
                  TabBar(
                      tabs: [
                        Tab(text: 'All'),
                        Tab(text: 'My foods'),
                        Tab(text: 'My meals'),
                        Tab(text: 'Saved foods')
                      ],
                      controller: _tabController,
                      labelColor: textColor,
                      unselectedLabelColor:
                          isDark ? Color(0xFFB8C1B5) : Colors.grey,
                      indicatorColor: isDark ? Color(0xFF69FF89) : Colors.black,
                      indicatorWeight: 2,
                      indicatorSize: TabBarIndicatorSize.label,
                      labelStyle: TextStyle(
                        fontSize:
                            context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontSize:
                            context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w500,
                      )),
                  context.responsive.heightBox(20, min: 16, max: 23),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TabBarView(controller: _tabController, children: [
                  BlocBuilder<ProductsBloc, ProductsState>(
                    bloc: _productsBloc,
                    builder: (context, state) {
                      if (state is ProductsInitial) {
                        return DefaultsResultsWidget(
                          day: _day,
                          addMealType: _mealType,
                          usesImperialUnits:
                              false, // Will be updated from config
                        );
                      } else if (state is ProductsLoadingState) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 32),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      } else if (state is ProductsLoadedState) {
                        return state.products.isNotEmpty
                            ? ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: state.products.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16.0),
                                      child: Text(
                                        'Suggestions',
                                        style: TextStyle(
                                          fontSize: context.responsive
                                              .fontSize(22, min: 16, max: 25),
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                        ),
                                      ),
                                    );
                                  }
                                  return MealItemCard(
                                    day: _day,
                                    mealEntity: state.products[index - 1],
                                    addMealType: _mealType,
                                    usesImperialUnits: state.usesImperialUnits,
                                  );
                                })
                            : const NoResultsWidget();
                      } else if (state is ProductsFailedState) {
                        return ErrorDialog(
                          errorText: S.of(context).errorFetchingProductData,
                          onRefreshPressed: _onProductsRefreshButtonPressed,
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  BlocBuilder<FoodBloc, FoodState>(
                    bloc: _foodBloc,
                    builder: (context, state) {
                      if (state is FoodInitial) {
                        return _buildMyFoodsEmptyState(textColor, isDark);
                      } else if (state is FoodLoadingState) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 32),
                          child: CircularProgressIndicator(),
                        );
                      } else if (state is FoodLoadedState) {
                        return state.food.isNotEmpty
                            ? Column(
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 16.0),
                                    child: Text(
                                      'Suggestions',
                                      style: TextStyle(
                                        fontSize: context.responsive
                                            .fontSize(22, min: 16, max: 25),
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                      child: ListView.builder(
                                          itemCount: state.food.length,
                                          itemBuilder: (context, index) {
                                            return MealItemCard(
                                              day: _day,
                                              mealEntity: state.food[index],
                                              addMealType: _mealType,
                                              usesImperialUnits:
                                                  state.usesImperialUnits,
                                            );
                                          }))
                                ],
                              )
                            : _buildMyFoodsEmptyState(textColor, isDark);
                      } else if (state is FoodFailedState) {
                        return ErrorDialog(
                          errorText: S.of(context).errorFetchingProductData,
                          onRefreshPressed: _onFoodRefreshButtonPressed,
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  BlocBuilder<RecentMealBloc, RecentMealState>(
                      bloc: _recentMealBloc,
                      builder: (context, state) {
                        if (state is RecentMealLoadingState) {
                          return const Padding(
                            padding: EdgeInsets.only(top: 32),
                            child: CircularProgressIndicator(),
                          );
                        } else if (state is RecentMealLoadedState) {
                          return state.recentMeals.isNotEmpty
                              ? ListView.builder(
                                  itemCount: state.recentMeals.length,
                                  itemBuilder: (context, index) {
                                    return MealItemCard(
                                      day: _day,
                                      mealEntity: state.recentMeals[index],
                                      addMealType: _mealType,
                                      usesImperialUnits:
                                          state.usesImperialUnits,
                                    );
                                  })
                              : _buildMyMealsEmptyState(textColor, isDark);
                        } else if (state is RecentMealFailedState) {
                          return ErrorDialog(
                            errorText: S.of(context).noMealsRecentlyAddedLabel,
                            onRefreshPressed:
                                _onRecentMealsRefreshButtonPressed,
                          );
                        }
                        return const SizedBox();
                      }),
                  // 4th tab - Saved foods
                  _buildSavedFoodsEmptyState(textColor, isDark),
                ]),
              ),
            ),
            // Bottom buttons - Sticky
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: BoxDecoration(
                color: bgColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _onCustomAddButtonPressed(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                        foregroundColor: textColor,
                        elevation: 0,
                        padding:
                            EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              context.responsive.radius(32, min: 30, max: 34)),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Manual Add',
                              style: TextStyle(
                                fontSize: context.responsive
                                    .fontSize(14, min: 10, max: 16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Voice log functionality
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                        foregroundColor: textColor,
                        elevation: 0,
                        padding:
                            EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              context.responsive.radius(32, min: 30, max: 34)),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.mic_outlined, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Voice Log',
                              style: TextStyle(
                                fontSize: context.responsive
                                    .fontSize(14, min: 10, max: 16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ));
  }

  void _onProductsRefreshButtonPressed() {
    _productsBloc.add(const RefreshProductsEvent());
  }

  void _onFoodRefreshButtonPressed() {
    _foodBloc.add(const RefreshFoodEvent());
  }

  void _onRecentMealsRefreshButtonPressed() {
    _recentMealBloc.add(const LoadRecentMealEvent(searchString: ""));
  }

  void _onSearchSubmit(String inputText) {
    switch (_tabController.index) {
      case 0:
        _productsBloc.add(LoadProductsEvent(searchString: inputText));
        break;
      case 1:
        _foodBloc.add(LoadFoodEvent(searchString: inputText));
        break;
      case 2:
        _recentMealBloc.add(LoadRecentMealEvent(searchString: inputText));
        break;
    }
  }

  void _onBarcodeIconPressed() {
    Navigator.of(context).pushNamed(NavigationOptions.scannerRoute,
        arguments: ScannerScreenArguments(_day, _mealType.getIntakeType()));
  }

  void _onCustomAddButtonPressed(bool usesImperialUnits) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(S.of(context).createCustomDialogTitle),
            content: Text(S.of(context).createCustomDialogContent),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(), // close dialog
                  child: Text(S.of(context).dialogCancelLabel)),
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    _openEditMealScreen(usesImperialUnits);
                  },
                  child: Text(S.of(context).buttonYesLabel)),
            ],
          );
        });
  }

  void _openEditMealScreen(bool usesImperialUnits) {
    // TODO
    Navigator.of(context).pushNamed(NavigationOptions.editMealRoute,
        arguments: EditMealScreenArguments(
          _day,
          MealEntity.empty(),
          _mealType.getIntakeType(),
          usesImperialUnits,
        ));
  }

  Widget _buildMyFoodsEmptyState(Color textColor, bool isDark) {
    return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Can icon
            Text(
              '🥫',
              style: TextStyle(
                  fontSize: context.responsive.fontSize(80, min: 68, max: 88)),
            ),
            context.responsive.heightBox(24, min: 20, max: 27),
            Text(
              'My Foods',
              style: TextStyle(
                fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            context.responsive.heightBox(8, min: 6, max: 9),
            Text(
              'Add a custom food to your personal list.',
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
              ),
            ),
            context.responsive.heightBox(32, min: 28, max: 36),
            SizedBox(
              width: 280,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context)
                      .pushNamed(NavigationOptions.addFoodRoute);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1C1C1C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        context.responsive.radius(28, min: 26, max: 30)),
                  ),
                ),
                child: Text(
                  'Add food',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyMealsEmptyState(Color textColor, bool isDark) {
    return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Bowl and drink icon
            Image.asset(
              'assets/pngwing.com (1).png',
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            context.responsive.heightBox(24, min: 20, max: 27),
            Text(
              'My Meals',
              style: TextStyle(
                fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            context.responsive.heightBox(8, min: 6, max: 9),
            Text(
              'Quickly log your go-to meal combinations.',
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
              ),
            ),
            context.responsive.heightBox(32, min: 28, max: 36),
            SizedBox(
              width: 280,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context)
                      .pushNamed(NavigationOptions.createMealRoute);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1C1C1C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        context.responsive.radius(28, min: 26, max: 30)),
                  ),
                ),
                child: Text(
                  'Create meal',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedFoodsEmptyState(Color textColor, bool isDark) {
    return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Example card showing how to save
            Container(
              width: 300,
              padding: context.responsive.paddingAll(16, min: 12, max: 18),
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF2A2D2A) : Colors.grey[100],
                borderRadius: BorderRadius.circular(
                    context.responsive.radius(16, min: 14, max: 17)),
              ),
              child: Row(
                children: [
                  // Bookmark icon
                  Icon(
                    Icons.bookmark_border,
                    size: 24,
                    color: textColor,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '9 AM',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(12, min: 9, max: 13),
                            color:
                                isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                          ),
                        ),
                        Text(
                          'Smoked Salmon\nAvocado Salad',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(16, min: 12, max: 18),
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Quantity controls
                  Container(
                    padding: context.responsive.paddingSymmetric(
                        horizontal: 12,
                        vertical: 6,
                        minH: 9,
                        maxH: 13,
                        minV: 4,
                        maxV: 6),
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF3A3D3A) : Colors.white,
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(20, min: 18, max: 22)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.remove, size: 16, color: textColor),
                        SizedBox(width: 12),
                        Text('1', style: TextStyle(color: textColor)),
                        SizedBox(width: 12),
                        Icon(Icons.add, size: 16, color: textColor),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            context.responsive.heightBox(32, min: 28, max: 36),
            Text(
              'No saved foods yet',
              style: TextStyle(
                fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            context.responsive.heightBox(8, min: 6, max: 9),
            Text(
              'Tap 🔖 on any logged food to save here.',
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddMealScreenArguments {
  final AddMealType mealType;
  final DateTime day;

  AddMealScreenArguments(this.mealType, this.day);
}
