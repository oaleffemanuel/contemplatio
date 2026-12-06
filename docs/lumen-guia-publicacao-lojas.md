# Lumen — guia de publicação nas lojas

Nov 5, 2026 · @Olaff

O Lumen já compila para as duas lojas; faltam só três coisas suas: entrar com a conta Apple no Xcode, criar a chave de assinatura do Android e aceitar os contratos nas lojas. O código está commitado (`2814771`), o pacote Android (`.aab`, 93,6 MB) e o arquivo iOS (`.xcarchive`) saem sem erro.

A ordem que funciona melhor:

1. Modelo decidido: gratuito, com doação por Pix via WhatsApp no Android (seção abaixo).
2. Apple: conta no Xcode → criar o app no App Store Connect → eu envio o build → você preenche a ficha → revisão.
3. Google: criar a chave → criar o app no Play Console → teste fechado com 12 pessoas por 14 dias → produção.
4. Em paralelo: política de privacidade, capturas de tela e textos (eu preparo).

## Pago ou gratuito com doação

Recomendo gratuito, com uma tela “Apoie o Lumen” nos Ajustes que usa a compra dentro do app das próprias lojas. Cobrar pelo download derruba muito os downloads de um app devocional, e a doação paga a conta da loja sem fechar a porta para ninguém.

|  | Pago (ex.: R$ 9,90) | Gratuito + doação |
| --- | --- | --- |
| Quem baixa | Poucos; quase ninguém paga sem conhecer | Todos; quem gosta apoia |
| Comissão Apple | 15% (Small Business Program) | 15% sobre cada doação |
| Comissão Google | 15% | 15% sobre cada doação |
| Contratos e banco | Obrigatórios | Obrigatórios (só para a versão com doação) |
| Combina com o propósito | Pouco | Sim |

**Custo a cobrir:** Apple US$ 99 por ano; Google US$ 25 uma vez só. Com uma doação de R$ 9,90 (sobram uns R$ 8 depois da comissão), cerca de 70 doações por ano pagam a Apple (aproximado; depende do dólar).

**Por que não um Pix direto no app:** a Apple só aceita “gorjeta ao desenvolvedor” pela compra dentro do app (diretriz 3.1.1). Desde junho de 2026 o Brasil permite link para pagamento externo, mas com comissão de cerca de 15% e um pedido de autorização à Apple, então não compensa. Doação livre sem comissão só vale para entidades sem fins lucrativos aprovadas. No Google, a regra não fala de gorjeta; o caminho seguro é o mesmo sistema de compras.

**Como ficou no app (decidido em 05/11):** nos Ajustes, “Falar no WhatsApp” aparece nas duas lojas. No Android há também o cartão “Apoie o Lumen” com o botão “Doar via Pix”, que abre o seu WhatsApp com a mensagem pronta pedindo a chave Pix. No iPhone o cartão não aparece, porque a Apple recusa apps que pedem pagamento fora da compra dentro do app. Texto do cartão: *“O Lumen é gratuito e sem anúncios. Manter o app publicado nas lojas tem um custo todo ano. Se ele te ajuda a rezar, qualquer valor ajuda.”*

**Risco no Google:** a política de pagamentos do Google não fala de gorjeta ao desenvolvedor por Pix. Apps pequenos costumam passar, mas se o Google reclamar, basta tirar o cartão e publicar de novo. Se um dia quiser doação também no iPhone, o caminho é a compra dentro do app com três valores fixos, que exige contrato de apps pagos, conta bancária e formulário fiscal.

Fontes: [Diretrizes da App Store](https://developer.apple.com/app-store/review/guidelines/), [Small Business Program](https://developer.apple.com/app-store/small-business-program/), [Política de pagamentos do Google Play](https://support.google.com/googleplay/android-developer/answer/9858738), [Poder360 sobre o acordo Apple–Cade](https://www.poder360.com.br/poder-tech/apple-libera-apps-de-lojas-rivais-e-pagamentos-externos-no-brasil/).

## Apple App Store

Da conta ativa até o app na loja leva de 2 a 4 dias, quase todos esperando a revisão da Apple (normalmente 24 a 48 horas).

1. **Conferir a conta.** Em [developer.apple.com/account](https://developer.apple.com/account), veja se a assinatura do Apple Developer Program está ativa. Numa conta individual, o nome que aparece na loja como “vendedor” é o seu nome completo.
2. **Entrar no Xcode.** Abra o Xcode › Settings › Accounts › botão “+” › Apple ID e entre com a mesma conta. Me avise; eu ajusto o time no projeto e o Xcode cria o certificado de distribuição sozinho.
3. **Criar o app no App Store Connect.** Em [appstoreconnect.apple.com](https://appstoreconnect.apple.com) › Apps › “+” › Novo app:
   - Plataforma: iOS
   - Nome: “Lumen”. Esse nome precisa ser único na loja; se já existir, use “Lumen – Mistérios do Rosário”. Embaixo do ícone continua aparecendo só “Lumen”.
   - Idioma principal: Português (Brasil)
   - ID do pacote: `br.com.lumen.contemplacao` (se não aparecer na lista, eu registro antes)
   - SKU: `lumen-001` (código interno, ninguém vê)
4. **Eu envio o build.** Gero o arquivo e mando pelo Xcode. A Apple processa em 15 a 30 minutos e manda um e-mail quando terminar.
5. **Preencher a ficha** (aba do app › versão 1.0): textos, capturas de tela, URL de suporte e de privacidade (eu preparo tudo; ver seção abaixo). Categorias: Estilo de vida (principal) e Referência (secundária).
6. **Privacidade do app:** marque “Não coletamos dados”. O Lumen não tem login, anúncios nem análise de uso.
7. **Classificação etária:** responda “Nenhum” em tudo; sai 4+. As pinturas da Paixão mostram sofrimento, mas não são violência realista; se quiser ser conservador, marque “violência de desenho/fantasia: rara”.
8. **Preço e disponibilidade:** Gratuito; todos os países (ou só os de língua portuguesa).
9. **Escolher o build** na versão 1.0. A pergunta sobre criptografia já vem respondida pelo app.
10. **Informações para a revisão:** seu nome, telefone e e-mail; em notas: “O app não tem login. Todo o conteúdo é local e de domínio público ou licenciado.”
11. **Enviar para revisão.** Escolha “Liberar manualmente” para decidir o dia da estreia depois da aprovação.

Se a Apple recusar, a mensagem chega no App Store Connect e por e-mail. Me mande o texto e eu corrijo e reenvio.

## Google Play

No Android, o app só chega ao público depois de 14 dias de teste fechado com 12 pessoas, porque sua conta é pessoal. Por isso vale começar o teste o quanto antes, até antes da Apple.

1. **Criar a chave de assinatura** no Terminal do Mac (vai pedir uma senha e seus dados):

   ```
   mkdir -p ~/keys && keytool -genkey -v -keystore ~/keys/lumen-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   Guarde a senha e copie o arquivo `lumen-upload.jks` para um lugar seguro fora do Mac. Depois me passe o caminho e eu configuro o `android/key.properties` (o arquivo nunca vai para o GitHub).
2. **Conferir a conta** em [play.google.com/console](https://play.google.com/console): o Google pede verificação de identidade (documento) antes de liberar a publicação.
3. **Criar o app:** Criar app › nome “Lumen”, idioma Português (Brasil), tipo App, Gratuito; aceite as declarações.
4. **Tarefas do painel** (“Configurar seu app”), na ordem em que aparecem:
   - Política de privacidade: a URL que vou preparar
   - Acesso ao app: tudo disponível sem restrições
   - Anúncios: não
   - Classificação do conteúdo: questionário IARC, categoria “Referência, notícias ou educação”, tudo “não”
   - Público-alvo: 13 anos ou mais (marcar menores de 13 obriga a seguir as regras de apps para famílias)
   - Segurança dos dados: “O app não coleta nem compartilha dados”
   - Apps governamentais, recursos financeiros, saúde: não
5. **Ficha da loja:** descrição curta (até 80 caracteres), descrição completa, ícone 512×512, imagem de destaque 1024×500 e de 2 a 8 capturas de celular. Eu preparo todos.
6. **Teste fechado:** Testar › Teste fechado › criar faixa › enviar o `.aab` que eu gero.
   - Testadores: uma lista com o e-mail Google de pelo menos 12 pessoas com Android.
   - Cada uma abre o link de participação, aceita e instala pela Play Store.
   - Peça que ninguém saia do teste: quem sai e volta perde os dias contados.
7. **Pedir acesso à produção** no Painel depois dos 14 dias. O Google faz perguntas sobre o teste e responde em até 7 dias.
8. **Publicar em produção:** mesma versão, Produção › Criar versão › Enviar para revisão.

No primeiro envio, aceite o “Assinatura de apps do Google Play”: o Google guarda a chave definitiva e a sua vira só a chave de envio. Se um dia ela se perder, dá para trocar pelo suporte.

Fonte: [requisitos de teste para contas pessoais](https://support.google.com/googleplay/android-developer/answer/14151465).

## Materiais para as duas lojas

Tudo isto eu consigo preparar; só a URL pública da política de privacidade depende do seu ok, porque fica na internet com o seu nome.

| Item | Apple | Google | Quem faz |
| --- | --- | --- | --- |
| Política de privacidade (URL) | Obrigatória | Obrigatória | Eu escrevo e publico no seu GitHub Pages, com seu ok |
| URL de suporte | Obrigatória | E-mail basta | Você escolhe o e-mail de contato |
| Capturas de tela | iPhone 6,9” (1320×2868), até 10 | 2 a 8 de celular | Eu tiro no simulador |
| Imagem de destaque | — | 1024×500 | Eu faço com a logo |
| Ícone da loja | Sai do app | 512×512 | Pronto |
| Subtítulo / descrição curta | 30 caracteres | 80 caracteres | Eu escrevo |
| Descrição completa | até 4.000 caracteres | até 4.000 caracteres | Eu escrevo |
| Palavras-chave | 100 caracteres | — | Eu escrevo |
| Classificação etária | 4+ | IARC Livre | Você responde (respostas acima) |

Sugestão de subtítulo: “Contemplar os mistérios”. Palavras-chave: rosário, terço, mistérios, via sacra, oração, católico, arte sacra, contemplação, Maria, Escrivá.

Créditos que já estão no app e sustentam a revisão: pinturas em domínio público ou CC0 (Wikimedia Commons), textos de São Josemaria e da Santa Sé com fonte, antologia do Pe. Alberto Shintani com o Instagram dele, fontes EB Garamond e Inter (licença aberta).

## Textos para copiar no App Store Connect

Copie cada campo como está. Só dois dependem de você: a URL de suporte (proponho uma página no seu GitHub Pages, com seu ok) e o nome completo no copyright.

**Aba “Informações do app”**

| Campo | O que colocar |
| --- | --- |
| Nome | Lumen – Mistérios do Rosário |
| Subtítulo (30) | Contemplar os mistérios |
| Categoria principal | Estilo de vida |
| Categoria secundária | Referência |
| Direitos de conteúdo | Sim, contém conteúdo de terceiros e tenho os direitos (obras em domínio público, textos com fonte; antologia usada com autorização do Pe. Alberto Shintani) |
| Classificação etária | Responder “Nenhum”/“Não” em tudo |

**Aba da versão 1.0**

| Campo | O que colocar |
| --- | --- |
| Texto promocional (170) | Contemple os mistérios do Rosário e as estações da Via Sacra diante das grandes obras da arte sacra. Gratuito, sem anúncios e sem cadastro. |
| Palavras-chave (100) | terço,via sacra,oração,católico,arte sacra,Maria,Escrivá,meditação,Jesus,santo,igreja,rezar |
| URL de suporte | `https://oaleffemanuel.github.io/lumen/` (publicada) |
| URL de marketing | Deixe em branco (opcional) |
| Versão | 1.0 |
| Copyright | 2026 Aleff Silva |
| Login para a revisão | Desmarcar “Login necessário” |
| Notas para a revisão | O app não tem login nem compras. Todo o conteúdo fica no aparelho: pinturas em domínio público (Wikimedia Commons), textos de São Josemaria e da Santa Sé com fonte, e a antologia “A melodia do Calvário” usada com autorização do organizador, Pe. Alberto Shintani. |
| Liberação | Liberar manualmente |

**Aba “Privacidade do app”**

| Campo | O que colocar |
| --- | --- |
| URL da política de privacidade | `https://oaleffemanuel.github.io/lumen/privacidade` (publicada) |
| Coleta de dados | “Não, não coletamos dados deste app” |

**Aba “Preço e disponibilidade”:** Gratuito (R$ 0,00), todos os países.

**Descrição (cole inteira):**

```markdown
O Lumen é um app para contemplar a vida de Cristo com os olhos de Maria, diante das grandes obras da arte sacra.

Cada um dos vinte mistérios do Rosário vem acompanhado de cinco a sete pinturas de mestres como Murillo, Zurbarán, Velázquez, El Greco, Guido Reni e Rubens. Passe de uma obra a outra, demore-se nos detalhes e deixe que a imagem conduza a oração. Uma jaculatória acompanha cada mistério.

O QUE VOCÊ ENCONTRA
• Os mistérios do dia: gozosos, luminosos, dolorosos e gloriosos, segundo a carta Rosarium Virginis Mariae.
• Vias-Sacras completas, com uma pintura para cada estação: a de São Josemaria Escrivá, a do Papa Francisco (Coliseu, 2025) e a antologia “A melodia do Calvário”, organizada pelo Pe. Alberto Shintani.
• “Santo Rosário”, de São Josemaria, para meditar cada mistério com um santo.
• Um guia de contemplação baseado nos ensinamentos de São João Paulo II.
• Tema claro e escuro, ajuste do tamanho do texto e modo imersivo para olhar só a pintura.

O Lumen não é um contador de contas: é um lugar de silêncio para olhar, meditar e rezar.

Gratuito, sem anúncios, sem cadastro e sem coleta de dados. Todas as obras são de domínio público, com os créditos no app.
```

Capturas obrigatórias: iPhone “Dynamic Island (medium display)”, 1206 × 2622 (pasta \`iphone-6.3\`), e iPad 13”, 2064 × 2752 (pasta \`ipad-13\`). A pasta \`iphone-6.9\` (1320 × 2868) é opcional, para a aba “large display”. O “iPhone Duo” só passa a ser exigido em abril de 2027. As duas séries estão na pasta `~/Downloads/lumen-appstore/`.

## Checklist

Marque conforme for fazendo; o que é meu eu faço assim que a parte sua anterior estiver pronta.

**Você**

- [ ] Gratuito, com doação por Pix no WhatsApp só no Android (decidido)
- [ ] Entrar com a conta Apple no Xcode e me avisar
- [ ] Criar o app “Lumen” no App Store Connect
- [ ] Criar a chave Android (`keytool`) e guardar a senha e o backup
- [ ] Criar o app no Play Console e completar a verificação de identidade
- [ ] Reunir 12 pessoas com Android para o teste fechado
- [ ] Escolher o e-mail de contato e aprovar a página de privacidade no GitHub Pages
- [ ] Responder os questionários (privacidade, idade) e enviar para revisão

**Eu**

- [ ] Escrever e publicar a política de privacidade
- [ ] Tirar as capturas de tela e fazer a imagem de destaque
- [ ] Escrever subtítulo, descrições e palavras-chave
- [ ] Configurar a chave Android e gerar o `.aab` assinado
- [ ] Gerar e enviar o build iOS para o App Store Connect
- [ ] “Apoie o Lumen” (Android) e “Falar no WhatsApp” nos Ajustes (feito)
