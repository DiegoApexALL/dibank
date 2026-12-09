# Dibank

Dibank: controle de despesas de cartões de crédito usados por várias pessoas (mãe, cunhado, sogra…).

- **Início:** os cartões com a fatura do mês, a sobra do mês (ganhos − minhas despesas), as cobranças por pessoa e os próximos 6 meses já comprometidos.
- **Despesas:** parcelada (o app gera e controla as parcelas), à vista ou fixa mensal (recorrente, com fim opcional).
- **Cobranças:** a mensagem do mês por pessoa, separada por cartão, enviada pelo WhatsApp (`wa.me`) com a sua chave Pix no final. Quando a pessoa paga, você dá baixa.
- **Cadastros:** proprietário (você: nome, telefone e Pix), pessoas com WhatsApp e cartões com dia de vencimento e cor.

## Tecnologia

- Uma página estática (`index.html`), que pode ser publicada no GitHub Pages.
- Supabase: login por e-mail e senha, Postgres com RLS (cada usuário só acessa os próprios dados) e Realtime (para sincronizar o celular e o computador).
- Esquema do banco: `supabase/migrations/`.

A chave do arquivo `index.html` é a *publishable key* do Supabase, feita para ficar no navegador. A proteção dos dados vem das políticas de RLS.
