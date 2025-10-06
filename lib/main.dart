import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/memorama_viewmodel.dart';
import 'views/memorama_view.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => MemoramaViewModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MemoramaView(),
      ),
    ),
  );
}


