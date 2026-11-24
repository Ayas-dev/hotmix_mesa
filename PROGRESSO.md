# PROGRESSO — Hot Mix "mesa" (Flutter + SQLite)

Última atualização: Etapa 2 concluída (código escrito; **não compilado no ambiente de geração**, que não tem Flutter SDK. Testar no PC ou via GitHub Actions).

## Como rodar / gerar o APK
```bash
cd hotmix_mesa
flutter create --org br.hotmix --project-name hotmix_mesa .   # gera android/ sem sobrescrever lib/ e pubspec
flutter pub get
flutter run                  # teste em emulador/celular
flutter build apk --release  # APK em build/app/outputs/flutter-apk/app-release.apk
```

## Decisões técnicas
- Banco: SQLite local via `sqflite` (offline, arquivo `hotmix.db`).
- Valores monetários em REAL (reais); datas em ISO-8601.
- Sem gerenciador de estado externo por enquanto (StatefulWidget + repositórios).
- Seed copiado do protótipo: produtos, estoque, mesas, equipe.

## Etapas
- [x] 1. Estrutura, tema, schema SQLite + seed, navegação 5 abas, tela Início com dados reais
- [x] 2. Estoque (lista, filtro "baixo", busca, entrada/saída com validação, novo item, histórico)
- [ ] 3. Mesas e comandas (Salão, abrir mesa, adicionar itens)
- [ ] 4. Nova venda + pagamento (dinheiro/pix/débito/crédito) + baixa de estoque
- [ ] 5. Caixa (abrir, entrada/saída/sangria, esperado, fechar com diferença e justificativa)
- [ ] 6. Mais: equipe, escala de garçons, produtos e receitas
- [ ] 7. Relatórios (período, abas, salvar PDF/imprimir) e histórico de fechamentos
- [ ] 8. Testes, ajustes finais, ícone e nome do app

## Convenções
- `lib/core/eventos.dart`: chamar `notificarMudanca()` após qualquer escrita no banco; as telas ouvem `dadosAlterados` e recarregam (necessário porque o IndexedStack mantém as abas vivas).
- Repositórios em `lib/data/*_repo.dart`; telas em `lib/screens/`.
- Escritas em mais de uma tabela usam `db.transaction`.

## Bugs do protótipo a NÃO repetir
- Pagamento mostrava R$ 112,00 e a confirmação R$ 99,00: o total da venda deve vir sempre da soma dos itens da comanda.

## Pendências / dúvidas
- Login/permissões (Gerente, Caixa, Garçom): definir se haverá autenticação real.
- PDF/impressão: escolher pacotes (`pdf` + `printing`).

## Retomada em nova sessão
Abra este arquivo, siga a próxima etapa não marcada e atualize os checkboxes ao concluir.
