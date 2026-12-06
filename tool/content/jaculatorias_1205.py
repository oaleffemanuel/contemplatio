#!/usr/bin/env python3
"""Acrescenta 3 jaculatórias por mistério (lote 2026-12-05) em pt/la/it/fr/es.

Idempotente: só acrescenta a frase se ela ainda não estiver na lista.
  python3 tool/content/jaculatorias_1205.py
"""
import json, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# (set, número) -> {idioma: [3 frases]}
NEW = {
 ('joyful', 1): {
  'pt': ['Maria, cheia de graça, ensina-me a escutar.', 'Senhor, eis-me aqui: faça-se em mim a tua vontade.', 'Jesus, que eu guarde tua Palavra no coração.'],
  'la': ['Maria, gratia plena, doce me audire.', 'Domine, ecce adsum: fiat mihi voluntas tua.', 'Iesu, da ut verbum tuum in corde servem.'],
  'it': ['Maria, piena di grazia, insegnami ad ascoltare.', 'Signore, eccomi: si compia in me la tua volontà.', 'Gesù, che io custodisca la tua Parola nel cuore.'],
  'fr': ['Marie, pleine de grâce, apprends-moi à écouter.', 'Seigneur, me voici : que ta volonté se fasse en moi.', 'Jésus, que je garde ta Parole dans mon cœur.'],
  'es': ['María, llena de gracia, enséñame a escuchar.', 'Señor, aquí estoy: hágase en mí tu voluntad.', 'Jesús, que guarde tu Palabra en el corazón.'],
 },
 ('joyful', 2): {
  'pt': ['Maria, que minha alma também engrandeça o Senhor.', 'Jesus, que eu reconheça tua presença nos outros.', 'Nossa Mãe, dá-me alegria para levar Jesus a quem precisa.'],
  'la': ['Maria, anima quoque mea magnificet Dominum.', 'Iesu, da ut praesentiam tuam in aliis agnoscam.', 'Mater nostra, da mihi gaudium Iesum ferendi egentibus.'],
  'it': ['Maria, che anche l’anima mia magnifichi il Signore.', 'Gesù, che io riconosca la tua presenza negli altri.', 'Madre nostra, dammi la gioia di portare Gesù a chi ne ha bisogno.'],
  'fr': ['Marie, que mon âme aussi exalte le Seigneur.', 'Jésus, que je reconnaisse ta présence dans les autres.', 'Notre Mère, donne-moi la joie de porter Jésus à ceux qui en ont besoin.'],
  'es': ['María, que también mi alma proclame la grandeza del Señor.', 'Jesús, que reconozca tu presencia en los demás.', 'Madre nuestra, dame alegría para llevar a Jesús a quien lo necesita.'],
 },
 ('joyful', 3): {
  'pt': ['Menino Jesus, vem nascer no meu coração.', 'José, ensina-me a cuidar de Jesus e de Maria.', 'Glória a Deus nas alturas e paz na minha casa.'],
  'la': ['Iesu Infans, veni et nascere in corde meo.', 'Ioseph, doce me Iesum et Mariam custodire.', 'Gloria in excelsis Deo, et pax in domo mea.'],
  'it': ['Gesù Bambino, vieni a nascere nel mio cuore.', 'Giuseppe, insegnami a prendermi cura di Gesù e di Maria.', 'Gloria a Dio nell’alto dei cieli e pace nella mia casa.'],
  'fr': ['Enfant Jésus, viens naître dans mon cœur.', 'Joseph, apprends-moi à prendre soin de Jésus et de Marie.', 'Gloire à Dieu au plus haut des cieux, et paix dans ma maison.'],
  'es': ['Niño Jesús, ven a nacer en mi corazón.', 'José, enséñame a cuidar de Jesús y de María.', 'Gloria a Dios en el cielo y paz en mi casa.'],
 },
 ('joyful', 4): {
  'pt': ['Jesus, luz das nações, ilumina meus passos.', 'Maria, que eu una minhas dores às tuas.', 'Senhor, que eu espere em ti como Simeão e Ana.'],
  'la': ['Iesu, lumen gentium, illumina gressus meos.', 'Maria, da ut dolores meos tuis coniungam.', 'Domine, da ut in te sperem sicut Simeon et Anna.'],
  'it': ['Gesù, luce delle genti, illumina i miei passi.', 'Maria, che io unisca i miei dolori ai tuoi.', 'Signore, che io speri in te come Simeone e Anna.'],
  'fr': ['Jésus, lumière des nations, éclaire mes pas.', 'Marie, que j’unisse mes douleurs aux tiennes.', 'Seigneur, que j’espère en toi comme Syméon et Anne.'],
  'es': ['Jesús, luz de las naciones, ilumina mis pasos.', 'María, que una mis dolores a los tuyos.', 'Señor, que espere en ti como Simeón y Ana.'],
 },
 ('joyful', 5): {
  'pt': ['Jesus, que eu nunca te perca pelo pecado.', 'Maria, quando eu te procurar, mostra-me teu Filho.', 'Senhor, que eu cresça em sabedoria e em graça.'],
  'la': ['Iesu, ne umquam te per peccatum amittam.', 'Maria, cum te quaesiero, ostende mihi Filium tuum.', 'Domine, da ut proficiam sapientia et gratia.'],
  'it': ['Gesù, che io non ti perda mai per il peccato.', 'Maria, quando ti cerco, mostrami tuo Figlio.', 'Signore, che io cresca in sapienza e in grazia.'],
  'fr': ['Jésus, que je ne te perde jamais par le péché.', 'Marie, quand je te cherche, montre-moi ton Fils.', 'Seigneur, que je grandisse en sagesse et en grâce.'],
  'es': ['Jesús, que nunca te pierda por el pecado.', 'María, cuando te busque, muéstrame a tu Hijo.', 'Señor, que crezca en sabiduría y en gracia.'],
 },
 ('luminous', 1): {
  'pt': ['Jesus, que eu viva a graça do meu batismo.', 'Espírito Santo, desce sobre mim como desceste sobre Jesus.', 'Senhor, lava-me de novo: quero ser todo teu.'],
  'la': ['Iesu, da ut gratiam baptismatis mei vivam.', 'Spiritus Sancte, descende super me sicut super Iesum.', 'Domine, lava me iterum: totus tuus esse volo.'],
  'it': ['Gesù, che io viva la grazia del mio battesimo.', 'Spirito Santo, scendi su di me come scendesti su Gesù.', 'Signore, lavami di nuovo: voglio essere tutto tuo.'],
  'fr': ['Jésus, que je vive la grâce de mon baptême.', 'Esprit Saint, descends sur moi comme tu es descendu sur Jésus.', 'Seigneur, lave-moi de nouveau : je veux être tout à toi.'],
  'es': ['Jesús, que viva la gracia de mi bautismo.', 'Espíritu Santo, desciende sobre mí como descendiste sobre Jesús.', 'Señor, lávame de nuevo: quiero ser todo tuyo.'],
 },
 ('luminous', 2): {
  'pt': ['Jesus, abençoa as famílias e os que se amam.', 'Maria, repara no que falta à minha casa.', 'Senhor, guarda o melhor vinho para o fim.'],
  'la': ['Iesu, benedic familias et eos qui se diligunt.', 'Maria, aspice quid domui meae desit.', 'Domine, serva bonum vinum usque ad finem.'],
  'it': ['Gesù, benedici le famiglie e chi si vuole bene.', 'Maria, accorgiti di ciò che manca alla mia casa.', 'Signore, conserva il vino buono fino alla fine.'],
  'fr': ['Jésus, bénis les familles et ceux qui s’aiment.', 'Marie, vois ce qui manque à ma maison.', 'Seigneur, garde le bon vin jusqu’à la fin.'],
  'es': ['Jesús, bendice a las familias y a los que se aman.', 'María, fíjate en lo que falta en mi casa.', 'Señor, guarda el mejor vino para el final.'],
 },
 ('luminous', 3): {
  'pt': ['Jesus, que eu busque primeiro o teu Reino.', 'Senhor, dá-me um coração de pobre e de criança.', 'Jesus, perdoa-me: eu creio na tua misericórdia.'],
  'la': ['Iesu, da ut primum regnum tuum quaeram.', 'Domine, da mihi cor pauperis et parvuli.', 'Iesu, ignosce mihi: credo in misericordiam tuam.'],
  'it': ['Gesù, che io cerchi prima di tutto il tuo Regno.', 'Signore, dammi un cuore di povero e di bambino.', 'Gesù, perdonami: credo nella tua misericordia.'],
  'fr': ['Jésus, que je cherche d’abord ton Royaume.', 'Seigneur, donne-moi un cœur de pauvre et d’enfant.', 'Jésus, pardonne-moi : je crois en ta miséricorde.'],
  'es': ['Jesús, que busque primero tu Reino.', 'Señor, dame un corazón de pobre y de niño.', 'Jesús, perdóname: creo en tu misericordia.'],
 },
 ('luminous', 4): {
  'pt': ['Senhor, como é bom estarmos aqui contigo.', 'Jesus, mostra-me teu rosto.', 'Pai, que eu escute o teu Filho amado.'],
  'la': ['Domine, bonum est nos hic esse tecum.', 'Iesu, ostende mihi faciem tuam.', 'Pater, da ut Filium tuum dilectum audiam.'],
  'it': ['Signore, è bello per noi stare qui con te.', 'Gesù, mostrami il tuo volto.', 'Padre, che io ascolti il tuo Figlio amato.'],
  'fr': ['Seigneur, il est heureux que nous soyons ici avec toi.', 'Jésus, montre-moi ton visage.', 'Père, que j’écoute ton Fils bien-aimé.'],
  'es': ['Señor, qué bien se está aquí contigo.', 'Jesús, muéstrame tu rostro.', 'Padre, que escuche a tu Hijo amado.'],
 },
 ('luminous', 5): {
  'pt': ['Jesus, eu creio que estás aqui.', 'Senhor, eu não sou digno: mas dize uma palavra.', 'Jesus, faze de mim um sacrário vivo.'],
  'la': ['Iesu, credo te hic adesse.', 'Domine, non sum dignus: sed tantum dic verbo.', 'Iesu, fac me tabernaculum vivum.'],
  'it': ['Gesù, credo che tu sei qui.', 'Signore, non sono degno: ma di’ soltanto una parola.', 'Gesù, fa’ di me un tabernacolo vivo.'],
  'fr': ['Jésus, je crois que tu es là.', 'Seigneur, je ne suis pas digne : mais dis seulement une parole.', 'Jésus, fais de moi un tabernacle vivant.'],
  'es': ['Jesús, creo que estás aquí.', 'Señor, no soy digno: pero di una sola palabra.', 'Jesús, haz de mí un sagrario vivo.'],
 },
 ('sorrowful', 1): {
  'pt': ['Pai, não se faça a minha vontade, mas a tua.', 'Jesus, que eu não te deixe sozinho.', 'Senhor, dá-me força quando a oração custar.'],
  'la': ['Pater, non mea voluntas, sed tua fiat.', 'Iesu, ne te solum relinquam.', 'Domine, da mihi robur cum oratio difficilis est.'],
  'it': ['Padre, non sia fatta la mia, ma la tua volontà.', 'Gesù, che io non ti lasci solo.', 'Signore, dammi forza quando pregare costa fatica.'],
  'fr': ['Père, que ce ne soit pas ma volonté, mais la tienne.', 'Jésus, que je ne te laisse pas seul.', 'Seigneur, donne-moi la force quand prier me coûte.'],
  'es': ['Padre, que no se haga mi voluntad, sino la tuya.', 'Jesús, que no te deje solo.', 'Señor, dame fuerza cuando rezar me cueste.'],
 },
 ('sorrowful', 2): {
  'pt': ['Jesus, por tuas chagas, cura as minhas.', 'Senhor, que eu ofereça o cansaço do corpo.', 'Jesus, dá-me pureza: corpo e alma para ti.'],
  'la': ['Iesu, per vulnera tua sana mea.', 'Domine, da ut lassitudinem corporis offeram.', 'Iesu, da mihi puritatem: corpus et animam tibi.'],
  'it': ['Gesù, per le tue piaghe guarisci le mie.', 'Signore, che io offra la stanchezza del corpo.', 'Gesù, dammi purezza: corpo e anima per te.'],
  'fr': ['Jésus, par tes plaies guéris les miennes.', 'Seigneur, que j’offre la fatigue de mon corps.', 'Jésus, donne-moi la pureté : corps et âme pour toi.'],
  'es': ['Jesús, por tus llagas, cura las mías.', 'Señor, que ofrezca el cansancio del cuerpo.', 'Jesús, dame pureza: cuerpo y alma para ti.'],
 },
 ('sorrowful', 3): {
  'pt': ['Jesus, que eu aceite ser esquecido por amor.', 'Senhor, guarda-me da crítica e da ironia.', 'Jesus, Rei de espinhos, eu te escolho.'],
  'la': ['Iesu, da ut propter amorem oblivisci patiar.', 'Domine, custodi me a detractione et irrisione.', 'Iesu, Rex spinis coronate, te eligo.'],
  'it': ['Gesù, che io accetti di essere dimenticato per amore.', 'Signore, custodiscimi dalla critica e dall’ironia.', 'Gesù, Re coronato di spine, io scelgo te.'],
  'fr': ['Jésus, que j’accepte d’être oublié par amour.', 'Seigneur, garde-moi de la critique et de l’ironie.', 'Jésus, Roi couronné d’épines, je te choisis.'],
  'es': ['Jesús, que acepte ser olvidado por amor.', 'Señor, líbrame de la crítica y de la ironía.', 'Jesús, Rey coronado de espinas, te elijo a ti.'],
 },
 ('sorrowful', 4): {
  'pt': ['Jesus, que eu seja teu Cirineu.', 'Senhor, quando eu cair, ajuda-me a levantar.', 'Maria, encontra-me no caminho.'],
  'la': ['Iesu, da ut sim Cyrenaeus tuus.', 'Domine, cum cecidero, adiuva me surgere.', 'Maria, occurre mihi in via.'],
  'it': ['Gesù, che io sia il tuo Cireneo.', 'Signore, quando cado, aiutami a rialzarmi.', 'Maria, vienimi incontro lungo la strada.'],
  'fr': ['Jésus, que je sois ton Cyrénéen.', 'Seigneur, quand je tombe, aide-moi à me relever.', 'Marie, viens à ma rencontre sur le chemin.'],
  'es': ['Jesús, que sea tu Cireneo.', 'Señor, cuando caiga, ayúdame a levantarme.', 'María, sal a mi encuentro en el camino.'],
 },
 ('sorrowful', 5): {
  'pt': ['Pai, em tuas mãos entrego o meu espírito.', 'Jesus, lembra-te de mim no teu Reino.', 'Maria, eis o teu filho: recebe-me.'],
  'la': ['Pater, in manus tuas commendo spiritum meum.', 'Iesu, memento mei in regno tuo.', 'Maria, ecce filius tuus: suscipe me.'],
  'it': ['Padre, nelle tue mani consegno il mio spirito.', 'Gesù, ricordati di me nel tuo Regno.', 'Maria, ecco tuo figlio: accoglimi.'],
  'fr': ['Père, entre tes mains je remets mon esprit.', 'Jésus, souviens-toi de moi dans ton Royaume.', 'Marie, voici ton fils : accueille-moi.'],
  'es': ['Padre, en tus manos encomiendo mi espíritu.', 'Jesús, acuérdate de mí en tu Reino.', 'María, ahí tienes a tu hijo: recíbeme.'],
 },
 ('glorious', 1): {
  'pt': ['Jesus vivo, caminha comigo como em Emaús.', 'Senhor, que eu não procure entre os mortos quem vive.', 'Aleluia: Cristo venceu a morte e o pecado.'],
  'la': ['Iesu vivens, ambula mecum sicut in Emmaus.', 'Domine, ne quaeram viventem cum mortuis.', 'Alleluia: Christus mortem et peccatum vicit.'],
  'it': ['Gesù vivo, cammina con me come a Emmaus.', 'Signore, che io non cerchi tra i morti colui che è vivo.', 'Alleluia: Cristo ha vinto la morte e il peccato.'],
  'fr': ['Jésus vivant, marche avec moi comme à Emmaüs.', 'Seigneur, que je ne cherche pas le Vivant parmi les morts.', 'Alléluia : le Christ a vaincu la mort et le péché.'],
  'es': ['Jesús vivo, camina conmigo como en Emaús.', 'Señor, que no busque entre los muertos al que vive.', 'Aleluya: Cristo ha vencido la muerte y el pecado.'],
 },
 ('glorious', 2): {
  'pt': ['Jesus, tu estás comigo todos os dias.', 'Senhor, que eu não fique parado olhando para o céu.', 'Jesus, prepara-me um lugar junto de ti.'],
  'la': ['Iesu, tu mecum es omnibus diebus.', 'Domine, ne stem aspiciens in caelum.', 'Iesu, para mihi locum apud te.'],
  'it': ['Gesù, tu sei con me tutti i giorni.', 'Signore, che io non resti fermo a guardare il cielo.', 'Gesù, preparami un posto accanto a te.'],
  'fr': ['Jésus, tu es avec moi tous les jours.', 'Seigneur, que je ne reste pas immobile à regarder le ciel.', 'Jésus, prépare-moi une place auprès de toi.'],
  'es': ['Jesús, tú estás conmigo todos los días.', 'Señor, que no me quede parado mirando al cielo.', 'Jesús, prepárame un lugar junto a ti.'],
 },
 ('glorious', 3): {
  'pt': ['Vem, Espírito Santo, enche o meu coração.', 'Espírito Santo, dá-me teus dons: sabedoria e fortaleza.', 'Maria, Esposa do Espírito Santo, reza por mim.'],
  'la': ['Veni, Sancte Spiritus, reple cor meum.', 'Spiritus Sancte, da mihi dona tua: sapientiam et fortitudinem.', 'Maria, Sponsa Spiritus Sancti, ora pro me.'],
  'it': ['Vieni, Spirito Santo, riempi il mio cuore.', 'Spirito Santo, dammi i tuoi doni: sapienza e fortezza.', 'Maria, Sposa dello Spirito Santo, prega per me.'],
  'fr': ['Viens, Esprit Saint, remplis mon cœur.', 'Esprit Saint, donne-moi tes dons : sagesse et force.', 'Marie, Épouse de l’Esprit Saint, prie pour moi.'],
  'es': ['Ven, Espíritu Santo, llena mi corazón.', 'Espíritu Santo, dame tus dones: sabiduría y fortaleza.', 'María, Esposa del Espíritu Santo, ruega por mí.'],
 },
 ('glorious', 4): {
  'pt': ['Maria, elevada ao Céu, puxa-me para o alto.', 'Nossa Mãe, espera por mim lá no Céu.', 'Maria, que eu cuide do meu corpo: é templo de Deus.'],
  'la': ['Maria, in caelum assumpta, trahe me sursum.', 'Mater nostra, exspecta me in caelo.', 'Maria, da ut corpus meum curem: templum Dei est.'],
  'it': ['Maria, assunta in Cielo, attirami verso l’alto.', 'Madre nostra, aspettami in Cielo.', 'Maria, che io abbia cura del mio corpo: è tempio di Dio.'],
  'fr': ['Marie, élevée au Ciel, attire-moi vers le haut.', 'Notre Mère, attends-moi au Ciel.', 'Marie, que je prenne soin de mon corps : il est temple de Dieu.'],
  'es': ['María, elevada al Cielo, llévame hacia lo alto.', 'Madre nuestra, espérame en el Cielo.', 'María, que cuide mi cuerpo: es templo de Dios.'],
 },
 ('glorious', 5): {
  'pt': ['Salve, Rainha, Mãe de misericórdia.', 'Maria, Rainha da paz, reina na minha família.', 'Nossa Mãe, que eu te ame como Jesus te ama.'],
  'la': ['Salve, Regina, Mater misericordiae.', 'Maria, Regina pacis, regna in familia mea.', 'Mater nostra, da ut te amem sicut Iesus te amat.'],
  'it': ['Salve, Regina, Madre di misericordia.', 'Maria, Regina della pace, regna nella mia famiglia.', 'Madre nostra, che io ti ami come ti ama Gesù.'],
  'fr': ['Salut, ô Reine, Mère de miséricorde.', 'Marie, Reine de la paix, règne dans ma famille.', 'Notre Mère, que je t’aime comme Jésus t’aime.'],
  'es': ['Dios te salve, Reina y Madre de misericordia.', 'María, Reina de la paz, reina en mi familia.', 'Madre nuestra, que te ame como Jesús te ama.'],
 },
}

def path(lang):
    return os.path.join(ROOT, 'assets', 'data' if lang == 'pt' else f'i18n/{lang}', 'rosary.json')

for lang in ['pt', 'la', 'it', 'fr', 'es']:
    p = path(lang); data = json.load(open(p)); added = 0
    for s in data['sets']:
        for m in s['mysteries']:
            for line in NEW[(s['id'], m['number'])][lang]:
                if line not in m['meditations']:
                    m['meditations'].append(line); added += 1
    json.dump(data, open(p, 'w'), ensure_ascii=False, indent=2); open(p, 'a').write('\n')
    print(lang, '+', added)
