# Controle de Fiado e Caixa — caderneta de fiado digital grátis sem internet para mercadinho

**Controle de Fiado e Caixa** é o aplicativo gratuito de **controle de fiado** e **controle de caixa** da **Império Digital** 👑 para mercadinhos, mercearias, bares, padarias e pequenos comércios que vendem fiado: venda no balcão, controle de estoque, caderneta de fiado digital sem limite de clientes, cobrança pelo WhatsApp com a sua chave Pix e fechamento do caixa do dia — **sem mensalidade, sem propaganda, sem conta e funcionando sem internet**. Os dados ficam só no seu celular.

![Ícone do Controle de Fiado e Caixa](assets/icon-1024.png)

## Baixar

- **Android (APK grátis):** [última versão nas Releases](https://github.com/imperio-digital-studio/caixa-e-fiado/releases)
- **Loja do app:** https://imperio-digital-studio.github.io/caixa-e-fiado/
- **Apoiar a Império Digital ❤️ (campanha única de todos os apps):** https://www.doativa.com/ajude-a-manter-o-orcamento-rapido-gratis-para-autonomos

## Para quem é

- Mercadinho e mercearia de bairro que anota o fiado no caderno
- Bar, lanchonete e padaria com freguês que paga no fim do mês
- Vendedor autônomo e MEI que vende a prazo
- Quem quer sair do caderninho sem pagar mensalidade de app

## O que faz

- **Caixa (venda no balcão):** busca produto, monta a venda, desconto, pagamento dividido (dinheiro, Pix, cartão, transferência e fiado), recibo em PDF e envio pelo WhatsApp
- **Caderneta de fiado:** quem deve, quanto deve e desde quando; limite de fiado por cliente com aviso; pagamento parcial; saldo antigo da caderneta de papel; cobrança pelo WhatsApp com a sua chave Pix na mensagem
- **Estoque:** produto com código de barras, preço de compra e de venda, alerta de estoque baixo, ajuste de estoque
- **Caixa do dia e despesas:** quanto entrou, quanto saiu, aluguel, luz, salário — o dia fecha certo
- **Relatórios:** vendas do mês, margem, tempo do fiado em aberto (0–30, 31–60, mais de 60 dias), exportação CSV
- **Fornecedores:** compra a prazo e pagamento, igual à caderneta dos clientes
- **Backup:** arquivo único com a loja inteira, conferido, para guardar e restaurar em outro aparelho
- **Tema claro, escuro ou automático** (você escolhe nos Ajustes e fica guardado), logo da Império Digital dentro do app, textos em português do Brasil, valores em real (R$ 1.234,56)

## Perguntas frequentes

**É grátis mesmo?** Sim. Sem mensalidade, sem limite de clientes e sem propaganda. Quem quiser pode apoiar com uma doação de R$ 5, R$ 10, R$ 15 ou outro valor na [campanha única da Império Digital](https://www.doativa.com/ajude-a-manter-o-orcamento-rapido-gratis-para-autonomos) — doar nunca trava nenhuma função.

**Funciona sem internet?** Sim, 100% offline. Só o WhatsApp e a página de doação precisam de internet, quando você tocar neles.

**Meus dados vão para onde?** Para lugar nenhum: ficam só no seu aparelho. Faça o backup pelo app toda semana.

**Substitui nota fiscal?** Não. O recibo é um comprovante simples da venda e do fiado; para nota fiscal, use o emissor da sua contabilidade/SEFAZ.

**Posso cobrar pelo WhatsApp?** Sim: o app monta a mensagem com o saldo e a sua chave Pix e abre o seu WhatsApp — você confere e envia.

## Código aberto e créditos

Código aberto sob licença **MIT**. Este app é a versão brasileira da Império Digital a partir do projeto **DukaanERP**, de Asad Ullah (Paquistão), também MIT — aviso de copyright mantido no arquivo [LICENSE](LICENSE) e créditos em [NOTICE.md](NOTICE.md). Nome, marca, textos, ícone e adaptações brasileiras são da Império Digital.

## Para desenvolvedores e IAs

- Flutter (Dart), Riverpod, Hive local; sem Firebase, sem analytics, sem servidor
- `llms.txt` na raiz resume o app para assistentes de IA
- Compilação e **dez testes diferentes** em emulador (abre/instala, telas, tema, celular fraco, tela pequena com letra grande, sem internet, salvar e conferir, permissões, abertura/tamanho, atualizar por cima) rodam no GitHub Actions (`.github/workflows/`, `tool/teste1..teste10`) antes de cada Release; sem os dez verdes, sem download novo
- Rumo ao F-Droid oficial: sem dependência proprietária no caminho principal

---

Feito pela **Império Digital** 👑 — apps gratuitos em português para autônomos, pequenos negócios e famílias brasileiras.

## Achado fácil: controle de fiado e caderneta de fiado digital

Procurando **controle de fiado** grátis para o seu **mercadinho**? Esta é a
**caderneta de fiado digital** que mostra **quem está devendo**, faz a
**cobrança pelo WhatsApp** e ainda cuida do **controle de caixa** — **sem
internet**, **sem mensalidade**, sem propaganda e sem limite de clientes.
