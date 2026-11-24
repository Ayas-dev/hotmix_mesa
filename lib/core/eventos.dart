import 'package:flutter/foundation.dart';

/// Avisa as telas que os dados do banco mudaram (estoque, vendas, caixa...).
/// As telas ouvem e recarregam sozinhas, mesmo dentro do IndexedStack.
final ValueNotifier<int> dadosAlterados = ValueNotifier<int>(0);

void notificarMudanca() => dadosAlterados.value++;
