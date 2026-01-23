import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/coin_bloc.dart';
import 'bloc/coin_event.dart';
import 'repository/coin_repository.dart';
import 'screens/coins_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coins',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) => CoinBloc(
          repository: CoinRepository(),
        )..add(const LoadCoins()),
        child: const CoinsScreen(),
      ),
    );
  }
}
