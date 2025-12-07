package com.example.recipe_finder

import androidx.compose.foundation.layout.padding
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.icons.Icons
import androidx.compose.material3.icons.filled.Explore
import androidx.compose.material3.icons.filled.Favorite
import androidx.compose.material3.icons.filled.Home
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.example.recipe_finder.ui.screens.ExploreScreen
import com.example.recipe_finder.ui.screens.FavouritesScreen
import com.example.recipe_finder.ui.screens.HomeScreen
import com.example.recipe_finder.ui.screens.MealDetailScreen
import com.example.recipe_finder.ui.screens.OnboardingScreen

enum class RootDestination(val route: String) {
    Onboarding("onboarding"),
    Home("home"),
    Explore("explore"),
    Favourites("favourites"),
    Detail("detail/{mealId}")
}

data class BottomDestination(
    val route: String,
    val label: String,
    val icon: androidx.compose.ui.graphics.vector.ImageVector
)

private val bottomDestinations = listOf(
    BottomDestination(RootDestination.Home.route, "Home", Icons.Filled.Home),
    BottomDestination(RootDestination.Explore.route, "Explore", Icons.Filled.Explore),
    BottomDestination(RootDestination.Favourites.route, "Favourite", Icons.Filled.Favorite)
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RecipeFinderAppRoot() {
    val navController = rememberNavController()

    Scaffold(
        bottomBar = {
            val backStackEntry by navController.currentBackStackEntryAsState()
            val currentRoute = backStackEntry?.destination?.route
            if (currentRoute != RootDestination.Onboarding.route) {
                NavigationBar {
                    bottomDestinations.forEach { dest ->
                        val selected = currentRoute == dest.route
                        NavigationBarItem(
                            selected = selected,
                            onClick = {
                                navController.navigate(dest.route) {
                                    popUpTo(navController.graph.findStartDestination().id) {
                                        saveState = true
                                    }
                                    launchSingleTop = true
                                    restoreState = true
                                }
                            },
                            icon = { Icon(dest.icon, contentDescription = dest.label) },
                            label = { Text(dest.label) }
                        )
                    }
                }
            }
        }
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = RootDestination.Onboarding.route,
            modifier = Modifier.padding(innerPadding)
        ) {
            composable(RootDestination.Onboarding.route) {
                OnboardingScreen(
                    onContinue = {
                        navController.navigate(RootDestination.Home.route) {
                            popUpTo(RootDestination.Onboarding.route) {
                                inclusive = true
                            }
                        }
                    }
                )
            }
            composable(RootDestination.Home.route) {
                HomeScreen(
                    openMealDetail = { id -> navController.navigate("detail/$id") },
                    openCategoryMeals = { category ->
                        navController.navigate("${RootDestination.Explore.route}?category=$category")
                    }
                )
            }
            composable(RootDestination.Explore.route) {
                ExploreScreen(
                    openMealDetail = { id -> navController.navigate("detail/$id") }
                )
            }
            composable(RootDestination.Favourites.route) {
                FavouritesScreen(
                    openMealDetail = { id -> navController.navigate("detail/$id") }
                )
            }
            composable(RootDestination.Detail.route) { backStack ->
                val mealId = backStack.arguments?.getString("mealId") ?: ""
                MealDetailScreen(mealId = mealId)
            }
        }
    }
}


