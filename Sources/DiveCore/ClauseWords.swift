import Foundation

/// The words that divide a request into commands, in the other languages OsmoDive listens in. Each becomes its English twin
/// before Clauses looks at the sentence, so "abre o Mail, vê a caixa de entrada, depois abre o Notas" is divided by the same rules
/// as "open Mail, check the inbox, then open Notes". The words the owner said never change, only what Clauses compares.
///
/// One entry per line of English, words and phrases separated by commas, without accents or case. A word that is missing only
/// means that part waits for the end of talk. A wrong one can start a part too early, so when in doubt, leave it out.
/// Corrections from people who speak these languages are welcome.
extension Clauses {
    /// Tests pick a language here. Nil is the one chosen under Listening.
    @TaskLocal static var language: String?
    static var spoken: Spoken { Spoken.language(language ?? SpeechLanguage.current.code) }

    private static let own: [String: [(String, String)]] = [
        "pt": [
            ("and", "e"), ("then", "depois, em seguida, e ai, dai, ai, logo depois, depois disso, na sequencia, apos isso"), ("also", "tambem, ao mesmo tempo, enquanto isso"),
            ("actually", "na verdade, quer dizer, ou melhor, alias, digo"), ("instead", "em vez disso"), ("no", "nao"), ("wait", "espera, espere, pera, perai"), ("sorry", "desculpa, desculpe"), ("cancel", "cancela, cancele"),
            ("please", "por favor, por gentileza, voce pode, voce poderia, voce consegue, tu pode, tu podes, tu consegue, pode, poderia, podes, consegue, da pra, da para, eu quero, quero, eu queria, queria, eu preciso, preciso, vamos, bora, eu quero que voce, quero que voce, eu quero que tu, quero que tu, eu queria que voce, queria que voce"),
            ("now", "agora"), ("just", "so, apenas"), ("so", "entao, ta, ta bom, bom, certo, beleza"), ("hey", "ei, oi, ola"),
            ("the", "o, a, os, as"), ("a", "um, uma"), ("my", "meu, minha, meus, minhas"), ("in", "no, na, nos, nas, em"), ("to", "para, pra, pro, ao, aos"), ("that", "que"), ("how", "como"),
            ("it", "ele, ela, isso, isto, dele, dela, nele, nela"), ("this", "esse, essa, este, esta"), ("them", "eles, elas, esses, essas, estes, estas"), ("here", "aqui"), ("there", "ali, la"), ("first", "primeiro, primeira"), ("results", "resultado, resultados"),
            ("open", "abre, abra, abrir, inicia, inicie, iniciar"), ("quit", "encerra, encerre, encerrar"), ("close", "fecha, feche, fechar"),
            ("reply", "responde, responda, responder"), ("send", "manda, mande, mandar, envia, envie, enviar"), ("forward", "encaminha, encaminhe, encaminhar"), ("call", "liga para, liga pra, liga pro, ligue para, ligue pra, ligar para, ligar pra, telefona, telefone para"),
            ("search", "pesquisa, pesquise, pesquisar, busca, busque, buscar, procura, procure, procurar"), ("find", "acha, ache, achar, encontra, encontre, encontrar"),
            ("play", "toca, toque, tocar, reproduz, reproduza, reproduzir, bota pra tocar, coloca pra tocar, bota para tocar, coloca para tocar, da play, da play em"), ("pause", "pausa, pausar"), ("resume", "retoma, retome, retomar"), ("skip", "pula, pule, pular"),
            ("set", "define, defina, definir"), ("turn", "liga, ligue, ligar, desliga, desligue, desligar, ativa, ative, ativar, desativa, desative, desativar, aumenta, aumente, aumentar, diminui, diminua, diminuir, abaixa, abaixe, abaixar"),
            ("switch", "muda, mude, mudar, troca, troque, trocar"), ("go", "vai, va, ir, volta, volte, voltar, entra, entrar, acessa, acesse, acessar"),
            ("click", "clica, clique, clicar"), ("press", "aperta, aperte, apertar, pressiona, pressione, pressionar"), ("select", "seleciona, selecione, selecionar, escolhe, escolha, escolher"), ("mark", "marca, marque, marcar"),
            ("scroll", "rola, role, rolar, desce, desca, descer, sobe, suba, subir"), ("type", "digita, digite, digitar"), ("write", "escreve, escreva, escrever"), ("writing", "escrevendo, dizendo, falando"),
            ("called", "chamado, chamada, chamados, chamadas, com o nome, com o titulo, com titulo, intitulado, intitulada"),
            ("make", "cria, crie, criar, faz, faca, fazer"), ("add", "adiciona, adicione, adicionar, acrescenta, acrescente, acrescentar, inclui, inclua, incluir"),
            ("remind", "lembra, lembre, lembrar"), ("schedule", "agende, agendar, marca uma reuniao, marque uma reuniao, marcar uma reuniao"), ("check", "ve, veja, ver, da uma olhada em, da uma olhada no, da uma olhada na, da uma olhada, olha, olhe, olhar, confere, confira, conferir, verifica, verifique, verificar, checa, cheque, checar"),
            ("show", "mostra, mostre, mostrar, exibe, exiba, exibir"), ("read", "le, leia, ler"), ("copy", "copia, copie, copiar"), ("paste", "cola, cole, colar"), ("save", "salva, salve, salvar"), ("download", "baixa, baixe, baixar"),
            ("delete", "apaga, apague, apagar, exclui, exclua, excluir, deleta, delete, deletar"), ("remove", "remove, remova, remover, tira, tire, tirar"), ("move", "move, mova, mover, arrasta, arraste, arrastar"), ("rename", "renomeia, renomeie, renomear"),
            ("share", "compartilha, compartilhe, compartilhar, partilha, partilhe, partilhar"), ("mute", "silencia, silencie, silenciar, tira o som, tirar o som"), ("put", "coloca, coloque, colocar, bota, bote, botar, poe, ponha, por no, por na"),
            ("minimize", "minimiza, minimize, minimizar"), ("maximize", "maximiza, maximize, maximizar"), ("hide", "esconde, esconda, esconder, oculta, oculte, ocultar"), ("print", "imprime, imprima, imprimir"), ("undo", "desfaz, desfaca, desfazer"),
            ("tell", "avisa, avise, avisar, diz, diga, dizer, fala, fale, falar, conta, conte, contar"), ("ask", "pergunta, pergunte, perguntar"), ("note", "anota, anote, anotar"),
        ],
        "es": [
            ("and", "y"), ("then", "luego, despues, y luego, y despues, a continuacion"), ("also", "tambien, al mismo tiempo, mientras tanto"), ("actually", "en realidad, mejor dicho, digo, o mejor"), ("instead", "en vez de eso, en su lugar"),
            ("wait", "espera, espere"), ("sorry", "perdon, perdona"), ("cancel", "cancela, cancele"), ("please", "por favor, puedes, podrias, me puedes, me podrias, quiero que, quisiera que"), ("now", "ahora"), ("just", "solo"), ("so", "bueno, vale, entonces"), ("hey", "oye, hola"),
            ("the", "el, la, los, las"), ("a", "un, una"), ("my", "mi, mis"), ("in", "en"), ("to", "a, al, para"), ("that", "que"), ("how", "como"), ("it", "eso, esto, lo"), ("this", "este, esta, ese, esa"), ("first", "primer, primero, primera"), ("results", "resultado, resultados"),
            ("open", "abre, abra, abrir"), ("quit", "sal de, salir de"), ("close", "cierra, cierre, cerrar"), ("reply", "responde, responda, responder, contesta, contestar"), ("send", "envia, envie, enviar, manda, mande, mandar"), ("forward", "reenvia, reenviar"), ("call", "llama, llame, llamar"),
            ("search", "busca, busque, buscar"), ("find", "encuentra, encuentre, encontrar"), ("play", "reproduce, reproducir, toca, tocar, pon musica"), ("pause", "pausa, pausar"), ("skip", "salta, saltar"), ("turn", "enciende, encender, apaga, apagar, activa, activar, desactiva, desactivar, sube, subir, baja el, baja la"),
            ("switch", "cambia, cambiar"), ("go", "ve, ir, vuelve, volver"), ("click", "clica, pincha, haz clic, hacer clic"), ("press", "pulsa, pulsar, presiona, presionar"), ("select", "selecciona, seleccionar, elige, elegir"), ("scroll", "desplaza, desplazate, baja, bajar"),
            ("type", "teclea, teclear"), ("write", "escribe, escriba, escribir"), ("writing", "escribiendo, diciendo"), ("called", "llamado, llamada, con el nombre, titulado, titulada"), ("make", "crea, crear, haz, hacer"), ("add", "anade, anadir, agrega, agregar"),
            ("remind", "recuerdame, recuerda, recordar"), ("schedule", "programa, programar"), ("check", "revisa, revisar, comprueba, comprobar, mira, mirar"), ("show", "muestra, muestrame, mostrar, ensename"), ("read", "lee, leer, leeme"), ("copy", "copia, copiar"), ("paste", "pega, pegar"),
            ("save", "guarda, guardar"), ("download", "descarga, descargar"), ("delete", "borra, borrar, elimina, eliminar"), ("remove", "quita, quitar"), ("move", "mueve, mover"), ("share", "comparte, compartir"), ("mute", "silencia, silenciar"), ("put", "pon, poner"),
            ("minimize", "minimiza, minimizar"), ("maximize", "maximiza, maximizar"), ("hide", "oculta, ocultar, esconde, esconder"), ("print", "imprime, imprimir"), ("undo", "deshaz, deshacer"), ("tell", "dile, di, decir, avisa, avisar"), ("ask", "pregunta, preguntale, preguntar"), ("note", "anota, anotar"),
        ],
        "fr": [
            ("and", "et"), ("then", "puis, ensuite, et puis, et ensuite, apres ca, apres cela"), ("also", "aussi, en meme temps, pendant ce temps"), ("actually", "en fait, enfin non, plutot"), ("instead", "a la place"), ("no", "non"), ("wait", "attends, attendez"), ("sorry", "pardon, desole"), ("cancel", "annule, annulez"),
            ("please", "s'il te plait, s'il vous plait, tu peux, vous pouvez, tu pourrais, vous pourriez, peux tu, pouvez vous, je veux que tu, je voudrais que tu"), ("now", "maintenant"), ("just", "juste"), ("so", "bon, alors, ok"), ("hey", "he, salut, bonjour"),
            ("the", "le, la, les"), ("a", "un, une"), ("my", "mon, ma, mes"), ("in", "dans, sur"), ("to", "a, au, aux, pour"), ("that", "que"), ("how", "comment"), ("it", "ca, cela"), ("this", "ce, cet, cette"), ("first", "premier, premiere"), ("results", "resultat, resultats"),
            ("open", "ouvre, ouvrez, ouvrir, lance, lancez, lancer"), ("quit", "quitte, quittez, quitter"), ("close", "ferme, fermez, fermer"), ("reply", "reponds, repondez, repondre"), ("send", "envoie, envoyez, envoyer"), ("forward", "transfere, transferez, transferer"), ("call", "appelle, appelez, appeler"),
            ("search", "cherche, cherchez, chercher, recherche, recherchez, rechercher"), ("find", "trouve, trouvez, trouver"), ("play", "joue, jouez, jouer, mets de la musique"), ("pause", "mets en pause, mettez en pause"), ("skip", "saute, sautez, passe cette"), ("turn", "allume, allumez, allumer, eteins, eteignez, eteindre, active, activez, activer, desactive, desactivez, desactiver, augmente, augmentez, augmenter, baisse, baissez, baisser"),
            ("switch", "change, changez, changer, passe a, passez a"), ("go", "va, allez, aller, reviens, revenez, retourne, retournez"), ("click", "clique, cliquez, cliquer"), ("press", "appuie, appuyez, appuyer"), ("select", "selectionne, selectionnez, selectionner, choisis, choisissez, choisir"), ("scroll", "defile, defiler, fais defiler, descends, descendez, remonte, remontez"),
            ("type", "tape, tapez, taper"), ("write", "ecris, ecrivez, ecrire"), ("writing", "en disant, en ecrivant, disant"), ("called", "appele, appelee, nomme, nommee, intitule, intitulee"), ("make", "cree, creez, creer, fais, faites, faire"), ("add", "ajoute, ajoutez, ajouter"),
            ("remind", "rappelle moi, rappelez moi"), ("schedule", "planifie, planifiez, planifier"), ("check", "verifie, verifiez, verifier, regarde, regardez, regarder"), ("show", "montre, montrez, montrer, affiche, affichez, afficher"), ("read", "lis, lisez, lire"), ("copy", "copie, copiez, copier"), ("paste", "colle, collez, coller"),
            ("save", "enregistre, enregistrez, enregistrer, sauvegarde, sauvegardez"), ("download", "telecharge, telechargez, telecharger"), ("delete", "supprime, supprimez, supprimer, efface, effacez, effacer"), ("remove", "enleve, enlevez, enlever, retire, retirez, retirer"), ("move", "deplace, deplacez, deplacer"),
            ("share", "partage, partagez, partager"), ("mute", "coupe le son, coupez le son"), ("put", "mets, mettez, mettre"), ("minimize", "reduis, reduisez"), ("maximize", "agrandis, agrandissez"), ("hide", "masque, masquez, masquer, cache, cachez"), ("print", "imprime, imprimez, imprimer"),
            ("tell", "dis, dites, dire, previens, prevenez"), ("ask", "demande, demandez, demander"), ("note", "note, notez, noter"),
        ],
        "it": [
            ("and", "e, ed"), ("then", "poi, dopo, e poi, dopodiche, in seguito"), ("also", "anche, allo stesso tempo, nel frattempo"), ("actually", "anzi, in realta, volevo dire, cioe"), ("instead", "invece"), ("wait", "aspetta, aspetti"), ("sorry", "scusa, scusi"), ("cancel", "annulla, annulli"),
            ("please", "per favore, per piacere, puoi, potresti, mi puoi, mi potresti, voglio che, vorrei che"), ("now", "adesso, ora"), ("just", "solo"), ("so", "allora, bene, ok"), ("hey", "ehi, ciao"),
            ("the", "il, lo, la, i, gli, le"), ("a", "un, uno, una"), ("my", "mio, mia, miei, mie"), ("in", "nel, nella, su, sul, sulla"), ("to", "a, al, alla, per"), ("that", "che"), ("how", "come"), ("it", "esso, cio"), ("this", "questo, questa, quello, quella"), ("first", "primo, prima"), ("results", "risultato, risultati"),
            ("open", "apri, aprire, avvia, avviare"), ("quit", "esci da, uscire da"), ("close", "chiudi, chiudere"), ("reply", "rispondi, rispondere"), ("send", "manda, mandare, invia, inviare"), ("forward", "inoltra, inoltrare"), ("call", "chiama, chiamare"), ("search", "cerca, cercare"), ("find", "trova, trovare"),
            ("play", "riproduci, riprodurre, suona, metti la canzone, metti la musica"), ("pause", "metti in pausa"), ("resume", "riprendi, riprendere"), ("skip", "salta, saltare"), ("turn", "accendi, accendere, spegni, spegnere, attiva, attivare, disattiva, disattivare, alza, alzare, abbassa, abbassare"), ("set", "imposta, impostare"),
            ("switch", "cambia, cambiare, passa a, passa alla"), ("go", "vai, andare, torna, tornare"), ("click", "clicca, cliccare, fai clic"), ("press", "premi, premere"), ("select", "seleziona, selezionare, scegli, scegliere"), ("scroll", "scorri, scorrere, scendi, scendere, sali, salire"),
            ("type", "digita, digitare"), ("write", "scrivi, scrivere"), ("writing", "scrivendo, dicendo"), ("called", "chiamato, chiamata, intitolato, intitolata, dal titolo"), ("make", "crea, creare, fai, fare"), ("add", "aggiungi, aggiungere"), ("remind", "ricordami, ricorda, ricordare"), ("schedule", "programma, programmare"),
            ("check", "controlla, controllare, verifica, verificare, guarda, guardare"), ("show", "mostra, mostrami, mostrare, fammi vedere"), ("read", "leggi, leggimi, leggere"), ("copy", "copia, copiare"), ("paste", "incolla, incollare"), ("save", "salva, salvare"), ("download", "scarica, scaricare"),
            ("delete", "elimina, eliminare, cancella, cancellare"), ("remove", "rimuovi, rimuovere, togli, togliere"), ("move", "sposta, spostare"), ("share", "condividi, condividere"), ("mute", "disattiva l'audio, togli l'audio"), ("put", "metti, mettere"), ("hide", "nascondi, nascondere"), ("print", "stampa, stampare"),
            ("tell", "di', dille, digli, dire, avvisa, avvisare"), ("ask", "chiedi, chiedere"), ("note", "annota, annotare"),
        ],
        "de": [
            ("and", "und"), ("then", "dann, danach, und dann, und danach, anschliessend, als nachstes"), ("also", "auch, gleichzeitig, wahrenddessen, ausserdem"), ("actually", "eigentlich, ich meine, beziehungsweise"), ("instead", "stattdessen"), ("no", "nein"), ("wait", "warte, warten sie, moment"), ("sorry", "entschuldigung, sorry"), ("cancel", "abbrechen"),
            ("please", "bitte, kannst du, konntest du, konnen sie, konnten sie, ich mochte dass du"), ("now", "jetzt, nun"), ("just", "nur, mal"), ("so", "also, gut, ok"), ("hey", "hallo"),
            ("the", "der, die, das, den, dem"), ("a", "ein, eine, einen, einem, einer"), ("my", "mein, meine, meinen, meinem, meiner"), ("in", "im, auf"), ("to", "zu, zum, zur, an, fur"), ("that", "dass"), ("how", "wie"), ("it", "es, ihn, sie"), ("this", "dieser, diese, dieses, diesen"), ("first", "erste, ersten, erstes"), ("results", "ergebnis, ergebnisse"),
            ("open", "offne, offnen, starte, starten"), ("quit", "beende, beenden"), ("close", "schliess, schliesse, schliessen, schließ, schließe, schließen"), ("reply", "antworte, antworten"), ("send", "sende, senden, schick, schicke, schicken"), ("call", "ruf, rufe"), ("search", "such, suche, suchen, googel, google"), ("find", "finde, finden"),
            ("play", "spiel, spiele, spielen"), ("pause", "pausiere, pausieren"), ("skip", "uberspring, uberspringe"), ("turn", "schalte, schalt, dreh, drehe"), ("set", "stell, stelle"), ("switch", "wechsle, wechsel, wechseln"), ("go", "geh, gehe, gehen"), ("click", "klick, klicke, klicken"), ("press", "druck, drucke"),
            ("select", "wahle, wahl, markiere, markieren"), ("scroll", "scrolle, scrollen"), ("type", "tipp, tippe, tippen"), ("write", "schreib, schreibe, schreiben"), ("called", "namens, mit dem namen, mit dem titel"), ("make", "erstell, erstelle, erstellen, mach, mache, machen"), ("add", "fug, fuge"),
            ("remind", "erinnere, erinner"), ("schedule", "plane, planen"), ("check", "pruf, prufe, prufen, schau, schaue, check"), ("show", "zeig, zeige, zeigen"), ("read", "lies, lese, lesen"), ("copy", "kopier, kopiere, kopieren"), ("save", "speicher, speichere, speichern"), ("download", "lade"),
            ("delete", "losch, losche, loschen"), ("remove", "entfern, entferne, entfernen"), ("move", "verschieb, verschiebe, verschieben"), ("share", "teile, teilen"), ("minimize", "minimiere, minimieren"), ("maximize", "maximiere, maximieren"), ("hide", "verstecke, blende"), ("print", "druck aus, drucke aus"),
            ("tell", "sag, sage, sagen"), ("ask", "frag, frage, fragen"), ("note", "notier, notiere, notieren"),
        ],
        "nl": [
            ("and", "en"), ("then", "dan, daarna, en dan, en daarna, vervolgens"), ("also", "ook, tegelijkertijd, ondertussen"), ("actually", "eigenlijk, ik bedoel"), ("instead", "in plaats daarvan"), ("no", "nee"), ("wait", "wacht"), ("cancel", "annuleer"),
            ("please", "alsjeblieft, alstublieft, kun je, kan je, kunt u, zou je, wil je, ik wil dat je"), ("now", "nu"), ("just", "even, gewoon"), ("so", "dus, goed, oke"), ("hey", "hoi, hallo"),
            ("the", "de, het"), ("a", "een"), ("my", "mijn"), ("in", "op"), ("to", "naar, aan, voor"), ("that", "dat"), ("how", "hoe"), ("it", "hem, ze"), ("this", "deze, dit"), ("first", "eerste"), ("results", "resultaat, resultaten"),
            ("open", "open, start"), ("quit", "stop met, sluit af"), ("close", "sluit"), ("reply", "antwoord, beantwoord"), ("send", "stuur, verstuur, verzend"), ("call", "bel"), ("search", "zoek"), ("find", "vind"), ("play", "speel"), ("pause", "pauzeer"), ("resume", "hervat"), ("skip", "sla over"),
            ("turn", "zet, schakel"), ("switch", "wissel"), ("go", "ga"), ("click", "klik"), ("press", "druk"), ("select", "selecteer, kies"), ("type", "typ"), ("write", "schrijf"), ("called", "genaamd, met de naam, met de titel"), ("make", "maak"), ("add", "voeg"), ("remind", "herinner"), ("schedule", "plan"),
            ("check", "controleer, bekijk, check, kijk"), ("show", "toon, laat"), ("read", "lees"), ("copy", "kopieer"), ("paste", "plak"), ("save", "bewaar"), ("delete", "wis, verwijder"), ("move", "verplaats"), ("share", "deel"), ("mute", "demp"), ("minimize", "minimaliseer"), ("maximize", "maximaliseer"), ("hide", "verberg"),
            ("print", "druk af"), ("tell", "zeg, vertel"), ("ask", "vraag"), ("note", "noteer"),
        ],
        "cs": [
            ("and", "a"), ("then", "pak, potom, a pak, a potom, nasledne"), ("also", "taky, take, zaroven, mezitim"), ("actually", "vlastne, teda, chci rict"), ("instead", "misto toho"), ("no", "ne"), ("wait", "pockej, pockejte"), ("sorry", "promin, pardon"), ("cancel", "zrus to"),
            ("please", "prosim, prosim te, prosim vas, muzes, mohl bys, mohla bys, muzete, chci abys"), ("now", "ted, nyni"), ("just", "jen, jenom"), ("so", "tak, dobre, jasne"), ("hey", "hej, ahoj"),
            ("my", "muj, moje, moji, mou"), ("in", "v, ve, na"), ("to", "do, k, ke"), ("that", "ze"), ("how", "jak"), ("it", "to, ho, ji"), ("this", "tento, tuto, toto, tenhle, tuhle, tohle"), ("first", "prvni"), ("results", "vysledek, vysledky"),
            ("open", "otevri, otevrete, otevrit, spust, spustte, spustit"), ("quit", "ukonci, ukoncete, ukoncit"), ("close", "zavri, zavrete, zavrit"), ("reply", "odpovez, odpovezte, odpovedet"), ("send", "posli, poslete, poslat, odesli, odeslat"), ("forward", "preposli, preposlat"), ("call", "zavolej, zavolejte, zavolat"),
            ("search", "hledej, hledat, vyhledej, vyhledat"), ("find", "najdi, najdete, najit"), ("play", "prehraj, prehrat, pust, pustte, pustit, zahraj"), ("pause", "pozastav, pozastavit"), ("skip", "preskoc, preskocit"), ("turn", "zapni, zapnete, zapnout, vypni, vypnete, vypnout, zesil, zesilit, ztis, ztisit"), ("set", "nastav, nastavte, nastavit"),
            ("switch", "prepni, prepnete, prepnout"), ("go", "jdi, jdete, jit, vrat se"), ("click", "klikni, kliknete, kliknout"), ("press", "stiskni, stisknete, stisknout, zmackni, zmacknout"), ("select", "vyber, vyberte, vybrat, oznac, oznacit"), ("scroll", "sjed, sjet, posun, posunout"), ("write", "napis, napiste, napsat"),
            ("called", "s nazvem, jmenem"), ("make", "vytvor, vytvorte, vytvorit, udelej, udelat"), ("add", "pridej, pridejte, pridat"), ("remind", "pripomen, pripomente, pripomenout"), ("schedule", "naplanuj, naplanovat"), ("check", "zkontroluj, zkontrolovat, podivej se, over"), ("show", "ukaz, ukazte, ukazat, zobraz, zobrazit"), ("read", "precti, prectete, precist"),
            ("copy", "zkopiruj, zkopirovat, kopiruj"), ("paste", "vloz, vlozte, vlozit"), ("save", "uloz, ulozte, ulozit"), ("download", "stahni, stahnete, stahnout"), ("delete", "smaz, smazte, smazat"), ("remove", "odstran, odstranit, odeber"), ("move", "presun, presunout"), ("share", "sdilej, sdilet"), ("put", "dej, dejte, dat"),
            ("minimize", "minimalizuj, minimalizovat"), ("maximize", "maximalizuj, maximalizovat"), ("hide", "skryj, skryt, schovej"), ("print", "vytiskni, vytisknout"), ("undo", "vrat zpet, vrat to zpet"), ("tell", "rekni, reknete, rict"), ("ask", "zeptej se, zeptat se"), ("note", "poznamenej, zapis"),
        ],
        "sk": [
            ("and", "a"), ("then", "potom, a potom, nasledne"), ("also", "tiez, aj, zaroven, medzitym"), ("actually", "vlastne, chcem povedat"), ("instead", "namiesto toho"), ("no", "nie"), ("wait", "pockaj, pockajte"), ("sorry", "prepac, pardon"), ("please", "prosim, prosim ta, mozes, mohol by si, mohla by si, mozete, chcem aby si"),
            ("now", "teraz"), ("just", "len, iba"), ("so", "tak, dobre"), ("hey", "hej, ahoj"), ("my", "moj, moja, moje, moju"), ("in", "v, vo, na"), ("to", "do, k, ku"), ("that", "ze"), ("how", "ako"), ("it", "to, ho, ju"), ("this", "tento, tuto, toto"), ("first", "prvy, prva, prve, prvu"), ("results", "vysledok, vysledky"),
            ("open", "otvor, otvorte, otvorit, spusti, spustite, spustit"), ("quit", "ukonci, ukoncite, ukoncit"), ("close", "zatvor, zatvorte, zatvorit, zavri, zavriet"), ("reply", "odpovedz, odpovedzte, odpovedat"), ("send", "posli, poslite, poslat, odosli, odoslat"), ("forward", "preposli, preposlat"), ("call", "zavolaj, zavolajte, zavolat"),
            ("search", "hladaj, hladat, vyhladaj, vyhladat"), ("find", "najdi, najdite, najst"), ("play", "prehraj, prehrat, pusti, pustite, pustit, zahraj"), ("pause", "pozastav, pozastavit"), ("skip", "preskoc, preskocit"), ("turn", "zapni, zapnite, zapnut, vypni, vypnite, vypnut, zosilni, stis"), ("set", "nastav, nastavte, nastavit"),
            ("switch", "prepni, prepnite, prepnut"), ("go", "chod, chodte, ist"), ("click", "klikni, kliknite, kliknut"), ("press", "stlac, stlacte, stlacit"), ("select", "vyber, vyberte, vybrat, oznac, oznacit"), ("scroll", "posun, posunut"), ("write", "napis, napiste, napisat"), ("called", "s nazvom, menom"),
            ("make", "vytvor, vytvorte, vytvorit, urob, urobit"), ("add", "pridaj, pridajte, pridat"), ("remind", "pripomen, pripomente, pripomenut"), ("check", "skontroluj, skontrolovat, pozri, pozriet"), ("show", "ukaz, ukazte, ukazat, zobraz, zobrazit"), ("read", "precitaj, precitajte, precitat"),
            ("copy", "skopiruj, skopirovat, kopiruj"), ("paste", "vloz, vlozte, vlozit"), ("save", "uloz, ulozte, ulozit"), ("download", "stiahni, stiahnite, stiahnut"), ("delete", "zmaz, zmazte, zmazat, vymaz, vymazat"), ("remove", "odstran, odstranit"), ("move", "presun, presunut"), ("put", "daj, dajte, dat"),
            ("hide", "skry, skryt, schovaj"), ("print", "vytlac, vytlacit"), ("tell", "povedz, povedzte, povedat"), ("ask", "opytaj sa, spytaj sa"), ("note", "poznamenaj, zapis"),
        ],
        "pl": [
            ("and", "i, oraz"), ("then", "potem, a potem, i potem, nastepnie, a nastepnie, pozniej"), ("also", "tez, takze, rowniez, jednoczesnie, w miedzyczasie"), ("actually", "wlasciwie, to znaczy, znaczy"), ("instead", "zamiast tego"), ("no", "nie"), ("wait", "czekaj, zaczekaj, poczekaj"), ("sorry", "przepraszam"), ("cancel", "anuluj"),
            ("please", "prosze, czy mozesz, mozesz, moglbys, moglabys, czy moze pan, chce zebys"), ("now", "teraz"), ("just", "tylko, po prostu"), ("so", "wiec, dobra, dobrze"), ("hey", "hej, czesc"), ("my", "moj, moja, moje, moja"), ("in", "w, we, na"), ("to", "do"), ("that", "ze"), ("how", "jak"),
            ("it", "to, go, je"), ("this", "ten, ta, te"), ("first", "pierwszy, pierwsza, pierwsze"), ("results", "wynik, wyniki"), ("open", "otworz, otworzyc, uruchom, uruchomic"), ("quit", "zakoncz, zakonczyc"), ("close", "zamknij, zamknac"), ("reply", "odpowiedz, odpisz, odpisac"), ("send", "wyslij, wyslac"), ("forward", "przekaz dalej"),
            ("call", "zadzwon, zadzwonic"), ("search", "szukaj, wyszukaj, wyszukac, poszukaj"), ("find", "znajdz, znalezc"), ("play", "odtworz, odtworzyc, zagraj, wlacz piosenke, wlacz muzyke"), ("pause", "wstrzymaj, zapauzuj"), ("resume", "wznow"), ("skip", "pomin"), ("turn", "wlacz, wlaczyc, wylacz, wylaczyc, podglosnij, przycisz, zwieksz, zmniejsz"),
            ("set", "ustaw, ustawic"), ("switch", "przelacz, przelaczyc, zmien"), ("go", "idz, przejdz, wroc"), ("click", "kliknij, kliknac"), ("press", "nacisnij, nacisnac, wcisnij"), ("select", "wybierz, wybrac, zaznacz, zaznaczyc"), ("scroll", "przewin, przewinac"), ("type", "wpisz, wpisac"), ("write", "napisz, napisac"),
            ("called", "o nazwie, zatytulowany, zatytulowana"), ("make", "utworz, utworzyc, stworz, stworzyc, zrob, zrobic"), ("add", "dodaj, dodac"), ("remind", "przypomnij, przypomniec"), ("schedule", "zaplanuj, zaplanowac"), ("check", "sprawdz, sprawdzic, zobacz"), ("show", "pokaz, pokazac, wyswietl"), ("read", "przeczytaj, przeczytac"),
            ("copy", "skopiuj, skopiowac"), ("paste", "wklej, wkleic"), ("save", "zapisz, zapisac"), ("download", "pobierz, pobrac"), ("delete", "usun, usunac, skasuj"), ("move", "przenies, przeniesc"), ("share", "udostepnij, udostepnic"), ("mute", "wycisz, wyciszyc"), ("put", "umiesc, wstaw"), ("minimize", "zminimalizuj"), ("maximize", "zmaksymalizuj"),
            ("hide", "ukryj, ukryc"), ("print", "wydrukuj, wydrukowac"), ("undo", "cofnij, cofnac"), ("tell", "powiedz, powiedziec"), ("ask", "zapytaj, spytaj"), ("note", "zanotuj"),
        ],
    ]
    /// "Me mostra", "mi mostri": a small word before the verb.
    private static let before: [String: Set<String>] = ["pt": ["me", "nos"], "es": ["me", "nos"], "it": ["mi", "ci"], "fr": ["me"]]

    /// A word after one of these, or after "the", "a", "my", "this" or "in", is a thing and not a command: "a conta" is an account, "conta" alone is "tell".
    private static let ofThe: [String: Set<String>] = ["pt": ["do", "da", "dos", "das", "outro", "outra"], "es": ["del", "otro", "otra"], "fr": ["du", "des", "autre"], "it": ["del", "della", "dei", "delle", "altro", "altra"], "de": ["vom"]]
    private static let things: Set<String> = ["the", "a", "my", "this", "in"]

    private struct Table { let twins: [[String]: String], longest: Int }
    private static let tables: [String: Table] = own.mapValues { lines in
        var twins: [[String]: String] = [:]
        for (english, said) in lines {
            for phrase in said.components(separatedBy: ",") { twins[Words.fold(phrase).split(separator: " ").map(String.init)] = english }
        }
        return Table(twins: twins, longest: twins.keys.map(\.count).max() ?? 1)
    }

    /// The words with the owner's language turned into English, each with how many said words it stands for.
    /// `pause`: whether a comma or full stop comes before word `i`.
    static func english(_ said: [String], words spoken: Spoken = spoken, pause: (Int) -> Bool = { _ in false }) -> [(key: String, count: Int)] {
        let code = spoken.code
        guard code != "en", let table = tables[code] else { return said.map { ($0, 1) } }
        let plain = said.map { Words.fold($0).replacingOccurrences(of: "’", with: "'") }
        func twin(_ i: Int) -> (key: String, count: Int)? {
            for n in stride(from: min(table.longest, plain.count - i), to: 0, by: -1) {
                if let key = table.twins[Array(plain[i..<(i + n)])] { return (key, n) }
            }
            return nil
        }
        var out: [(key: String, count: Int)] = [], i = 0
        while i < plain.count {
            // "Abre o Mail, para": the last words alone are a stop, also when they are ordinary words elsewhere.
            if i == 0 || pause(i), spoken.stops.contains(plain[i...].joined(separator: " ")) { out.append(("stop", plain.count - i)); break }
            if before[code]?.contains(plain[i]) == true, i + 1 < plain.count, let next = twin(i + 1), verbs.contains(next.key) { out.append(("please", 1)); i += 1; continue }
            var next = twin(i) ?? (said[i], 1)
            if i > 0, !pause(i), verbs.contains(next.key) || dictation.contains(next.key), things.contains(out.last?.key ?? "") || ofThe[code]?.contains(plain[i - 1]) == true { next = (said[i], 1) }
            out.append(next); i += next.count
        }
        return out
    }

    /// Numbers up to 99 that are one word: "dez" is 10. One is left out, it is the word for "a" in most of these languages.
    static func number(_ word: String) -> Int? { numbers[spoken.code]?[Words.fold(word)] }
    private static let numbers: [String: [String: Int]] = Dictionary(uniqueKeysWithValues: own.keys.map { code in
        let f = NumberFormatter(); f.numberStyle = .spellOut; f.locale = Locale(identifier: code)
        var found: [String: Int] = [:]
        for n in 2...99 { if let w = f.string(from: NSNumber(value: n)).map(Words.fold), !w.contains(where: { !$0.isLetter }) { found[w] = n } }
        return (code, found)
    })
}
