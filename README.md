# Finanças

App de finanças pessoais em HTML, CSS e JavaScript puros: contas, cartões, compras, faturas, assinaturas, lembretes, investimentos, metas e lançamentos futuros.

**Abrir:** https://mateusamorim17.github.io/financas/

- O app inteiro está em `index.html`, sem biblioteca externa. `sw.js` guarda a página para ela abrir sem internet, e `manifest.webmanifest` permite instalar na tela inicial.
- O login e os dados ficam no Supabase. A tabela e as regras estão em `supabase/financas.sql`: cada pessoa só lê e grava as próprias linhas.
- A chave que aparece no código é a pública (publishable). Ela não dá acesso a dado nenhum sem login.
- Entrar com Google, GitHub e outros: ligue o serviço no Supabase, em Authentication, Sign In / Providers. Os botões do Google e do GitHub ficam sempre à mostra e passam a funcionar na hora. Os outros aparecem quando são ligados. As chaves secretas ficam só no Supabase, nunca neste repositório.
