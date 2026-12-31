/// The words of Commands, by language. Each entry is a regular expression with the usual spelling; case and accents never count.
/// Corrections and additions from people who speak these languages are welcome.
extension Commands {
    static let pt = Commands(
        polite: "por favor|por gentileza|ei|ok|agora|(você )?(pode|poderia|consegue)( me)?|dá (pra|para)|(pra|para) mim|aí",
        whole: [
            ("copi(a|e|ar)( isso| isto| esse texto)?", "copy"), ("col(a|e|ar)( isso| isto| aqui)?", "paste"),
            ("(desfaz|desfazer|desfaça)( isso| isto)?", "undo"), ("(refaz|refazer|refaça)( isso| isto)?", "redo"), ("selecion(a|e|ar) tudo", "select all"),
            ("(aument(a|e|ar)|mais)( o)? zoom|aproxim(a|e|ar)", "zoom in"), ("(diminui|diminua|diminuir|reduz|reduzir|menos)( o)? zoom|afast(a|e|ar)", "zoom out"),
            ("página (abaixo|(para|pra) baixo)", "page down"), ("página (acima|(para|pra) cima)", "page up"),
            ("((me )?mostr(a|e|ar)|abr(e|a|ir)|v(er|eja))( as)?( minhas)? notificações|((me )?mostr(a|e|ar)|abr(e|a|ir)) a central de notificações", "show my notifications"),
            ("de novo|outra vez|mais", "again"), ("(só )?mais um (pouco|pouquinho)|um (pouco|pouquinho) mais", "a little more"),
            ("continua|continue", "keep going"), ("(continua|continue) (descendo|rolando)", "keep scrolling"), ("(continua|continue) subindo", "keep scrolling up"),
            ("(clica|clique|clicar)( aqui| aí| ali| nisso| nisto| nesse| neste| nele| nela)?", "click"),
            ("(clica|clique|clicar) duas vezes( aqui)?|(dá um |dê um )?(clique duplo|duplo clique)( aqui)?", "double click"),
            ("(clica|clique|clicar)( com)?( o)?( botão)? direito( aqui)?|botão direito", "right click"),
        ],
        tabs: [
            ("((abr(e|a|ir)|cri(a|e|ar)) )?(uma |outra )?(nova (aba|guia)|(aba|guia) nova)", "new tab"), ("((abr(e|a|ir)|cri(a|e|ar)) )?(uma |outra )?(nova janela|janela nova)", "new window"),
            ("fech(a|e|ar) (a |essa |esta )?(aba|guia)( atual)?", "close tab"), ("(reabr(e|a|ir)|abr(e|a|ir) de novo|recuper(a|e|ar)) (a )?(última )?(aba|guia)( fechada)?", "reopen last tab"),
            ("((vai|vá|ir|pass(a|e|ar)|mud(a|e|ar)) (para |pra )?)?(a )?(próxima (aba|guia)|(aba|guia) seguinte)", "next tab"),
            ("((vai|vá|ir|volt(a|e|ar)|pass(a|e|ar)|mud(a|e|ar)) (para |pra )?)?(a )?(aba|guia) anterior", "previous tab"),
        ],
        down: "(desce|desça|descer)( a (página|tela))?( (para|pra) baixo)?|rol(a|e|ar)( a (página|tela))?( (para|pra) baixo)?",
        up: "(sobe|suba|subir)( a (página|tela))?( (para|pra) cima)?|rol(a|e|ar)( a (página|tela))? (para|pra) cima",
        bottom: "(vai|vá|ir|desce|desça|descer|rol(a|e|ar))( a página)?( até| para| pra)?( o| ao| pro)? (fim|final)( da (página|tela))?|(desce|desça|descer) tudo",
        top: "(vai|vá|ir|volt(a|e|ar)|sobe|suba|subir|rol(a|e|ar))( a página)?( até| para| pra)?( o| ao| pro)? (topo( da (página|tela))?|(início|começo) da página)|(sobe|suba|subir) tudo",
        little: "(só |mais )?um (pouco|pouquinho)( mais)?", lot: "bastante|muito|bem mais", more: "mais", slowly: "devagar|devagarinho|lentamente",
        app: "app|aplicativo|aplicação|programa|pasta", article: "o|a|os|as|meu|minha|meus|minhas",
        vague: "um|uma|uns|umas|outro|outra|novo|nova|algum|alguma|esse|essa|este|esta|isso|isto", task: "e|depois|então|em|no|na|nos|nas|para|pra|pro|com|por|pelo|pela|sobre|até|que|se|quando|antes",
        within: "no|na|em", search: "pesquis(a|e|ar)|busc(a|ar)|busque|procur(a|e|ar)", about: "por", type: "digit(a|e|ar)",
        click: "clica|clique|clicar", press: "apert(a|e|ar)|pression(a|e|ar)", choose: "escolh(e|a|er)|selecion(a|e|ar)",
        on: "em|no|na|nos|nas|sobre|de|do|da", thing: "botão|link|aba|guia|caixa|ícone|menu|campo|opção",
        keys: [("(seta )?(para|pra) baixo|seta abaixo", "down"), ("(seta )?(para|pra) cima|seta acima", "up"), ("seta (para |pra )?(a )?esquerda", "left"), ("seta (para |pra )?(a )?direita", "right"),
               ("tecla|mais", ""), ("espaço", "space"), ("comando", "command"), ("controle|control", "control"), ("apagar", "delete")])

    static let es = Commands(
        polite: "por favor|oye|ok|vale|ahora|(me )?(puedes|podrías)",
        whole: [
            ("copi(a|ar)( esto| eso)?", "copy"), ("peg(a|ar)( esto| eso| aquí)?", "paste"), ("(deshaz|deshacer)( esto| eso)?", "undo"), ("(rehaz|rehacer)( esto| eso)?", "redo"),
            ("selecciona(r)? todo", "select all"), ("(aumenta|aumentar|más)( el)? zoom|acerca(r)?", "zoom in"), ("(reduce|reducir|disminuye|disminuir|menos)( el)? zoom|aleja(r)?", "zoom out"),
            ("página (abajo|hacia abajo)", "page down"), ("página (arriba|hacia arriba)", "page up"),
            ("(muestra|muéstrame|mostrar|abre|enséñame|ver)( las| mis)? notificaciones|(muestra|abre|abrir) el centro de notificaciones", "show my notifications"),
            ("otra vez|de nuevo|más", "again"), ("un (poco|poquito) más", "a little more"), ("sigue|continúa", "keep going"), ("sigue bajando|continúa bajando", "keep scrolling"), ("sigue subiendo|continúa subiendo", "keep scrolling up"),
            ("(haz |hacer )?clic( aquí| ahí| en esto| en eso)?|(clica|pincha)( aquí| ahí)?", "click"), ("(haz |hacer )?(doble clic|clic doble)( aquí)?", "double click"),
            ("(haz |hacer )?clic (derecho|con el botón derecho)( aquí)?|botón derecho", "right click"),
        ],
        tabs: [
            ("((abr(e|a|ir)) )?(una )?(nueva pestaña|pestaña nueva)", "new tab"), ("((abr(e|a|ir)) )?(una )?(nueva ventana|ventana nueva)", "new window"),
            ("(cierra|cierre|cerrar) (la |esta )?pestaña( actual)?", "close tab"), ("(reabre|reabrir|vuelve a abrir|recupera) (la )?(última )?pestaña( cerrada)?", "reopen last tab"),
            ("((ve|ir|pasa|cambia) a )?(la )?((siguiente|próxima) pestaña|pestaña siguiente)", "next tab"), ("((ve|ir|vuelve|pasa|cambia) a )?(la )?pestaña anterior", "previous tab"),
        ],
        down: "(baja|bajar|baje)( la página)?( (hacia |para )?abajo)?|(desplaza|desplázate|desliza)( la página)? (hacia |para )?abajo",
        up: "(sube|subir|suba)( la página)?( (hacia |para )?arriba)?|(desplaza|desplázate|desliza)( la página)? (hacia |para )?arriba",
        bottom: "(ve|ir|baja|bajar|desplázate)( hasta)?( al| el) final( de la página)?|(baja|bajar) del todo", top: "(ve|ir|sube|subir|vuelve)( hasta)?( al| el) (principio|inicio|comienzo) de la página|(sube|subir) del todo",
        little: "un (poco|poquito)( más)?", lot: "mucho|bastante", more: "más", slowly: "despacio|lentamente",
        app: "app|aplicación|programa|carpeta", article: "el|la|los|las|mi|mis", vague: "un|una|unos|unas|otro|otra|nuevo|nueva|algún|alguna|este|esta|ese|esa|esto|eso",
        task: "y|e|luego|después|en|para|con|por|sobre|hasta|que|si|cuando|antes|al",
        within: "en", search: "busca|buscar|busque", about: "por", type: "teclea|teclear",
        click: "haz clic|hacer clic|clic|clica|pincha", press: "pulsa|pulsar|presiona|presionar|aprieta", choose: "elige|elegir|escoge|selecciona|seleccionar",
        on: "en|sobre|de|del", thing: "botón|enlace|pestaña|casilla|icono|menú|campo|opción",
        keys: [("flecha (hacia )?(abajo)", "down"), ("flecha (hacia )?(arriba)", "up"), ("flecha (a la )?izquierda", "left"), ("flecha (a la )?derecha", "right"), ("tecla|más", ""),
               ("espacio", "space"), ("comando", "command"), ("intro", "return"), ("retroceso", "delete")])

    static let fr = Commands(
        polite: "s'il te plaît|s'il vous plaît|stp|ok|maintenant|(est-ce que )?(tu peux|vous pouvez|tu pourrais|vous pourriez)|(peux|pourrais)[- ]tu|(pouvez|pourriez)[- ]vous",
        whole: [
            ("copi(e|er|ez)( ça| ceci| cela)?", "copy"), ("coll(e|er|ez)( ça| ici)?", "paste"), ("(défais|défaire)( ça)?|annule la dernière action", "undo"), ("(refais|refaire|rétablis|rétablir)( ça)?", "redo"),
            ("tout sélectionner|sélectionn(e|er|ez) tout", "select all"), ("zoom avant|zoom(e|er|ez)|agrandi(s|r)", "zoom in"), ("zoom arrière|dézoom(e|er|ez)", "zoom out"),
            ("page (vers le |en )bas", "page down"), ("page (vers le |en )haut", "page up"),
            ("(montre|montrez|affiche|affichez|ouvre|ouvrez)([- ]moi)? (les |mes |le centre de )?notifications", "show my notifications"),
            ("encore|encore une fois", "again"), ("encore un peu|un peu plus", "a little more"), ("continue|continuez", "keep going"), ("continue(z)? (à|de) descendre", "keep scrolling"), ("continue(z)? (à|de) (re)?monter", "keep scrolling up"),
            ("cliqu(e|er|ez)( ici| là| dessus| là-dessus)?", "click"), ("(fais |faites )?(un )?double[- ]clic( ici)?|double[- ]clique( ici)?", "double click"), ("(fais |faites )?(un )?clic droit( ici)?", "right click"),
        ],
        tabs: [
            ("((ouvre|ouvrez|ouvrir) )?(un )?nouvel onglet", "new tab"), ("((ouvre|ouvrez|ouvrir) )?(une )?nouvelle fenêtre", "new window"), ("ferm(e|er|ez) (l'|cet )onglet( actuel)?", "close tab"),
            ("(rouvre|rouvrir|rouvrez) (l'onglet fermé|(le )?dernier onglet( fermé)?)", "reopen last tab"),
            ("((va|aller|allez|passe|passer|passez) à )?(l')?onglet suivant", "next tab"), ("((va|aller|allez|passe|passer|passez|reviens|retourne) à )?(l')?onglet précédent", "previous tab"),
        ],
        down: "(descends|descendez|descendre)( la page)?|(défile|défiler|défilez|fais défiler)( la page)?( vers le bas)?", up: "(monte|montez|monter|remonte|remontez|remonter)( la page)?|(défile|défiler|défilez|fais défiler)( la page)? vers le haut",
        bottom: "(va|allez|aller|descends|descendez|descendre) (tout en bas|à la fin|jusqu'en bas|jusqu'à la fin|en bas)( de la page)?|tout en bas",
        top: "(va|allez|aller|monte|remonte|remontez|remonter|retourne|reviens) (tout en haut|jusqu'en haut|en haut|au début)( de la page)?|tout en haut",
        little: "(encore )?un (petit )?peu( plus)?", lot: "beaucoup", more: "plus|encore", slowly: "lentement|doucement",
        app: "app|appli|application|programme|dossier", article: "le|la|les|l'|mon|ma|mes", vague: "un|une|des|du|autre|nouveau|nouvel|nouvelle|ce|cet|cette|ça|ceci",
        task: "et|puis|ensuite|dans|sur|pour|avec|par|en|vers|que|qui|si|quand|avant|après",
        within: "sur|dans", search: "cherch(e|er|ez)|recherch(e|er|ez)", about: nil, type: "tap(e|er|ez)",
        click: "cliqu(e|er|ez)", press: "appui(e|es)|appuyez|appuyer", choose: "choisi(s|r|ssez)|sélectionn(e|er|ez)",
        on: "sur|de|du|d'", thing: "bouton|lien|onglet|case|icône|menu|champ|option",
        keys: [("flèche (du |vers le )?bas", "down"), ("flèche (du |vers le )?haut", "up"), ("flèche (de )?(la )?gauche", "left"), ("flèche (de )?(la )?droite", "right"), ("touche|plus", ""),
               ("espace", "space"), ("commande", "command"), ("contrôle", "control"), ("entrée", "return"), ("échap|échappement", "escape"), ("retour arrière", "delete")])

    static let it = Commands(
        polite: "per favore|per piacere|ok|adesso|ora|(mi )?(puoi|potresti)",
        whole: [
            ("copia(re)?( questo)?", "copy"), ("incolla(re)?( qui| questo)?", "paste"), ("annulla l'ultima (azione|modifica)", "undo"), ("ripristina(re)?( l'ultima (azione|modifica))?", "redo"),
            ("seleziona(re)? tutto", "select all"), ("ingrandi(sci|re)|aumenta(re)? lo zoom", "zoom in"), ("rimpiccioli(sci|re)|(riduci|ridurre|diminuisci) lo zoom", "zoom out"),
            ("pagina (giù|in basso)", "page down"), ("pagina (su|in alto)", "page up"),
            ("(mostra|mostrami|apri|fammi vedere)( le)?( mie)? notifiche|(mostra|apri) (il )?centro notifiche", "show my notifications"),
            ("ancora|di nuovo", "again"), ("ancora un po'?|un po'? di più", "a little more"), ("continua", "keep going"), ("continua a (scendere|scorrere)", "keep scrolling"), ("continua a salire", "keep scrolling up"),
            ("(clicca|cliccare|fai clic)( qui| lì)?", "click"), ("(fai )?doppio clic( qui)?", "double click"), ("(fai )?clic destro( qui)?|clicca (con il |col )?(tasto )?destro", "right click"),
        ],
        tabs: [
            ("((apri|aprire) )?(una )?(nuova scheda|scheda nuova)", "new tab"), ("((apri|aprire) )?(una )?(nuova finestra|finestra nuova)", "new window"), ("chiud(i|ere) (la |questa )?scheda( attuale)?", "close tab"),
            ("riapr(i|ire) (la |l')?(ultima )?scheda( chiusa)?", "reopen last tab"), ("((vai|passa) alla )?(prossima scheda|scheda successiva)", "next tab"), ("((vai|passa|torna) alla )?scheda precedente", "previous tab"),
        ],
        down: "(scendi|scendere)( la pagina)?|(scorri|scorrere)( la pagina)?( in giù| giù| verso il basso| in basso)?", up: "(sali|salire)( la pagina)?|(scorri|scorrere)( la pagina)?( in su| su| verso l'alto| in alto)",
        bottom: "(vai|scendi|scorri|scendere|scorrere) (fino )?(in fondo|alla fine)( alla pagina| della pagina)?", top: "(vai|torna|sali|scorri|salire) (fino )?(in cima( alla pagina)?|all'inizio della pagina)",
        little: "(ancora )?un (po'?|pochino)( di più)?", lot: "molto|tanto", more: "di più|ancora", slowly: "lentamente|piano",
        app: "app|applicazione|programma|cartella", article: "il|lo|la|i|gli|le|l'|mio|mia|miei|mie", vague: "un|uno|una|un'|altro|altra|nuovo|nuova|questo|questa|quello|quella",
        task: "e|ed|poi|in|su|sul|sulla|nel|nella|per|con|da|che|se|quando|prima|dopo|a|al|alla",
        within: "su|in|nel|nella", search: "cerca|cercare", about: nil, type: "digita|digitare",
        click: "clicca|cliccare|fai clic", press: "prem(i|ere)", choose: "scegli|scegliere|seleziona|selezionare",
        on: "su|sul|sulla|sull'|sui|di|del|della", thing: "pulsante|bottone|link|scheda|casella|icona|menu|menù|campo|opzione",
        keys: [("freccia (in )?giù", "down"), ("freccia (in )?su", "up"), ("freccia (a )?sinistra", "left"), ("freccia (a )?destra", "right"), ("tasto|più", ""),
               ("spazio", "space"), ("comando", "command"), ("controllo", "control"), ("invio", "return")])

    static let de = Commands(
        polite: "bitte|hey|ok|okay|jetzt|mal|kannst du|könntest du|können sie|könnten sie",
        whole: [
            ("(kopier|kopiere|kopieren)( das)?|das kopieren", "copy"), ("einfügen|füge (das |es )?ein|hier einfügen", "paste"), ("rückgängig( machen)?|mach(e)? (das |es )?rückgängig", "undo"), ("wiederholen", "redo"),
            ("alles (auswählen|markieren)|markiere alles|wähle alles aus", "select all"), ("(hinein|rein|ran)zoomen|zoom(e)? (rein|ran|hinein)", "zoom in"), ("(heraus|raus)zoomen|zoom(e)? (raus|heraus)", "zoom out"),
            ("seite (runter|nach unten)", "page down"), ("seite (hoch|rauf|nach oben)", "page up"),
            ("(zeig|zeige|öffne)( mir)?( die| meine)? (mitteilungen|benachrichtigungen|mitteilungszentrale)", "show my notifications"),
            ("nochmal|noch mal|noch einmal|mehr", "again"), ("noch ein (bisschen|wenig|stück)|etwas mehr", "a little more"), ("weiter|mach weiter", "keep going"), ("weiter (runter )?scrollen|scroll(e)? weiter( runter)?", "keep scrolling"), ("weiter (hoch|rauf) scrollen|scroll(e)? weiter (hoch|rauf)", "keep scrolling up"),
            ("(klick|klicke|klicken)( hier| da| dort| darauf| drauf)?|(hier|da) klicken", "click"), ("doppelklick(en|e)?( hier)?", "double click"), ("rechtsklick(en)?( hier)?|rechts klicken|rechte maustaste", "right click"),
        ],
        tabs: [
            ("((öffne|öffnen|mach) )?(einen |ein )?neue(n|r|s) tab( öffnen| auf)?", "new tab"), ("((öffne|öffnen|mach) )?(ein )?neues fenster( öffnen| auf)?", "new window"),
            ("schlie(ss|ß)(e|en)? (den |diesen )?(aktuellen )?tab|(den |diesen )?tab schlie(ss|ß)en", "close tab"),
            ("(öffne )?(den )?(zuletzt |letzten )?geschlossenen tab( wieder| erneut)?( öffnen)?", "reopen last tab"),
            ("((geh|gehe|wechsle|wechsel) (zum|in den) )?nächste(n|r)? tab", "next tab"), ("((geh|gehe|wechsle|wechsel|zurück) (zum|in den) )?(vorherige|vorige)(n|r)? tab", "previous tab"),
        ],
        down: "(scroll|scrolle|scrollen|geh|gehe)( die seite)? (runter|herunter|nach unten)|(runter|nach unten)( scrollen)?|scroll|scrolle|scrollen", up: "(scroll|scrolle|scrollen|geh|gehe)( die seite)? (hoch|rauf|nach oben)|(hoch|rauf|nach oben)( scrollen)?",
        bottom: "(scroll|scrolle|scrollen|geh|gehe|spring|springe) (bis )?(zum ende|ans ende|zum seitenende|ganz (nach unten|runter))( der seite)?|ganz (nach unten|runter)( scrollen)?",
        top: "(scroll|scrolle|scrollen|geh|gehe|spring|springe) (zurück )?(zum anfang|an den anfang|zum seitenanfang|ganz (nach oben|hoch))( der seite)?|ganz (nach oben|hoch)( scrollen)?",
        little: "(noch )?ein (bisschen|wenig|stück|stückchen)|etwas", lot: "viel|weit", more: "weiter|mehr", slowly: "langsam",
        app: "app|programm|anwendung|ordner", article: "der|die|das|den|mein|meine|meinen", vague: "ein|eine|einen|einem|einer|andere|anderen|neue|neuen|neues|diese|diesen|dieses",
        task: "und|dann|danach|in|im|auf|für|mit|von|zu|zum|zur|bis|dass|wenn|bevor|nach|bei|an|am",
        within: "auf|bei|in|im", search: "such|suche|suchen", about: "nach", type: "tipp|tippe|tippen",
        click: "klick|klicke|klicken", press: "drück|drücke|drücken", choose: nil,
        on: "auf|von", thing: "knopf|button|schaltfläche|taste|link|tab|kästchen|symbol|menü|feld|option",
        keys: [("pfeil(taste)? (nach )?(unten|runter)", "down"), ("pfeil(taste)? (nach )?(oben|hoch)", "up"), ("pfeil(taste)? (nach )?links", "left"), ("pfeil(taste)? (nach )?rechts", "right"), ("taste|plus", ""),
               ("leertaste", "space"), ("befehl|befehlstaste", "command"), ("steuerung|strg", "control"), ("eingabe|eingabetaste", "return"), ("umschalt|umschalttaste", "shift"), ("rücktaste", "delete")])

    static let nl = Commands(
        polite: "alsjeblieft|alstublieft|graag|hé|ok|oké|nu|(kun|kan|wil|zou) je",
        whole: [
            ("kopieer( dit| dat)?|kopiëren", "copy"), ("plak( dit| dat| hier)?|plakken", "paste"), ("ongedaan maken|maak (dit |dat |het )?ongedaan", "undo"), ("opnieuw uitvoeren", "redo"),
            ("alles selecteren|selecteer alles", "select all"), ("inzoomen|zoom in", "zoom in"), ("uitzoomen|zoom uit", "zoom out"), ("pagina (omlaag|naar beneden)", "page down"), ("pagina (omhoog|naar boven)", "page up"),
            ("(toon|open|laat)( me)?( de| mijn)? meldingen( zien)?|(toon|open) (het )?berichtencentrum", "show my notifications"),
            ("nog een keer|nog eens|opnieuw|meer", "again"), ("nog een (beetje|stukje)|een beetje meer|iets meer", "a little more"), ("ga door|doorgaan", "keep going"), ("blijf scrollen|scroll door|ga door met scrollen", "keep scrolling"), ("blijf omhoog scrollen", "keep scrolling up"),
            ("(klik|klikken)( hier| daar| hierop| daarop)?", "click"), ("dubbelklik(ken)?( hier)?", "double click"), ("rechtsklik(ken)?( hier)?|klik met (de )?rechtermuisknop", "right click"),
        ],
        tabs: [
            ("((open|maak) )?(een )?nieuwe? (tabblad|tab)( openen)?", "new tab"), ("((open|maak) )?(een )?nieuw venster( openen)?", "new window"), ("sluit (het |de |dit |deze )?(huidige )?(tabblad|tab)|(tabblad|tab) sluiten", "close tab"),
            ("(heropen|open) (het |de )?(laatst(e)? )?gesloten (tabblad|tab)( opnieuw| weer)?", "reopen last tab"), ("(ga naar )?(het |de )?volgende (tabblad|tab)", "next tab"), ("(ga (terug )?naar )?(het |de )?vorige (tabblad|tab)", "previous tab"),
        ],
        down: "(scroll|scrol|scrollen|ga)( de pagina)? (omlaag|naar beneden)|(omlaag|naar beneden)( scrollen)?|scroll|scrol|scrollen", up: "(scroll|scrol|scrollen|ga)( de pagina)? (omhoog|naar boven)|(omhoog|naar boven)( scrollen)?",
        bottom: "(scroll|scrol|ga) (helemaal )?naar (het einde|de onderkant|het eind)( van de pagina)?|((scroll|scrol|ga) )?helemaal (naar beneden|omlaag)", top: "(scroll|scrol|ga) (helemaal )?(terug )?naar (de bovenkant|het begin)( van de pagina)?|((scroll|scrol|ga) )?helemaal (naar boven|omhoog)",
        little: "(nog )?een (beetje|stukje)", lot: "veel|een heel stuk", more: "verder|meer", slowly: "langzaam",
        app: "app|programma|map", article: "de|het|mijn", vague: "een|andere|nieuwe|nieuw|deze|dit|dat",
        task: "en|dan|daarna|in|op|voor|met|naar|tot|dat|als|wanneer|bij|om|over",
        within: "op|in|bij", search: "zoek|zoeken", about: "naar", type: "typ|typen",
        click: "klik|klikken", press: "druk|drukken", choose: "kies|kiezen|selecteer|selecteren",
        on: "op|van", thing: "knop|link|tabblad|tab|vakje|icoon|pictogram|menu|veld|optie",
        keys: [("pijl(tje)? (naar )?(beneden|omlaag)", "down"), ("pijl(tje)? (naar )?(boven|omhoog)", "up"), ("pijl(tje)? (naar )?links", "left"), ("pijl(tje)? (naar )?rechts", "right"), ("toets|plus", ""), ("spatie|spatiebalk", "space")])

    static let pl = Commands(
        polite: "proszę|hej|ok|teraz|(czy )?(możesz|mógłbyś|mogłabyś)",
        whole: [
            ("(kopiuj|skopiuj|skopiować)( to)?", "copy"), ("(wklej|wkleić)( to| tutaj)?", "paste"), ("(cofnij|cofnąć)( to)?", "undo"), ("(ponów|ponowić)( to)?", "redo"), ("zaznacz(yć)? wszystko", "select all"),
            ("powiększ|przybliż|powiększyć|przybliżyć", "zoom in"), ("pomniejsz|oddal|pomniejszyć|oddalić", "zoom out"), ("strona w dół", "page down"), ("strona w górę", "page up"),
            ("(pokaż|otwórz)( mi)?( moje)? (powiadomienia|centrum powiadomień)", "show my notifications"),
            ("jeszcze raz|ponownie|jeszcze|więcej", "again"), ("jeszcze (trochę|troszkę)|trochę więcej", "a little more"), ("kontynuuj", "keep going"), ("przewijaj( dalej)?|przewijaj w dół", "keep scrolling"), ("przewijaj w górę", "keep scrolling up"),
            ("(kliknij|kliknąć)( tutaj| tu| to| w to)?", "click"), ("(kliknij|kliknąć) (dwukrotnie|dwa razy)( tutaj)?|dwuklik|podwójne kliknięcie", "double click"), ("(kliknij|kliknąć) prawym( przyciskiem)?( myszy)?|prawy przycisk( myszy)?", "right click"),
        ],
        tabs: [
            ("((otwórz|otworzyć) )?now(a|ą) kart(a|ę)", "new tab"), ("((otwórz|otworzyć) )?nowe okno", "new window"), ("zamkn(ij|ąć) (tę |tą |bieżącą |aktualną )?kartę", "close tab"),
            ("(przywróć|otwórz ponownie) (ostatnią |ostatnio )?(zamkniętą )?kartę", "reopen last tab"), ("((przejdź do|przełącz na) )?następn(a|ą|ej) kart(a|ę|y)", "next tab"), ("((przejdź do|wróć do|przełącz na) )?poprzedni(a|ą|ej) kart(a|ę|y)", "previous tab"),
        ],
        down: "(przewiń|zjedź)( stronę)?( w dół| niżej)?", up: "(przewiń|wjedź)( stronę)? (w górę|wyżej)",
        bottom: "(przewiń|przejdź|zjedź)( stronę)? (na (sam )?dół|do końca|na koniec)( strony)?", top: "(przewiń|przejdź|wróć)( stronę)? (na (samą )?górę|do początku|na początek)( strony)?",
        little: "(jeszcze )?(trochę|troszkę|odrobinę)", lot: "dużo|mocno", more: "dalej|bardziej", slowly: "powoli|wolno",
        app: "aplikację|aplikacja|program|folder", article: "mój|moją|moje", vague: "nowy|nową|nowe|inny|inną|inne|ten|tę|to|jakiś|jakąś",
        task: "i|a|potem|następnie|w|we|na|do|dla|z|ze|o|po|od|że|żeby|jeśli|kiedy",
        within: "w|we|na", search: "wyszukaj|szukaj|poszukaj|znajdź", about: nil, type: nil,
        click: "kliknij|kliknąć", press: "naciśnij|wciśnij|nacisnąć", choose: "wybierz|wybrać",
        on: "w|na", thing: "przycisk|link|kartę|pole|ikonę|menu|opcję|klawisz",
        keys: [("strzałk(a|ę) w dół", "down"), ("strzałk(a|ę) w górę", "up"), ("strzałk(a|ę) w lewo", "left"), ("strzałk(a|ę) w prawo", "right"), ("klawisz|plus", ""), ("spacja|spację", "space")])

    static let cs = Commands(
        polite: "prosím|hej|ok|teď|(můžeš|mohl bys|mohla bys)",
        whole: [
            ("(kopíruj|zkopíruj|kopírovat|zkopírovat)( to)?", "copy"), ("(vlož|vložit)( to| sem)?", "paste"), ("vrať to( zpět)?|odvolat akci", "undo"), ("opakovat akci|zopakuj akci", "redo"),
            ("(vyber|označ|vybrat|označit) (vše|všechno)", "select all"), ("přibliž|zvětši|přiblížit|zvětšit", "zoom in"), ("oddal|zmenši|oddálit|zmenšit", "zoom out"), ("stránk(a|u) dolů", "page down"), ("stránk(a|u) nahoru", "page up"),
            ("(ukaž|otevři|zobraz)( mi)?( moje)? (oznámení|centrum oznámení)", "show my notifications"),
            ("znovu|ještě|ještě jednou|víc|více", "again"), ("ještě (trochu|kousek)|trochu víc", "a little more"), ("pokračuj", "keep going"),
            ("(klikni|kliknout)( sem| tady| tam| na to)?", "click"), ("dvojklik|(dvakrát klikni|klikni dvakrát)( sem)?|poklepej", "double click"), ("(klikni|kliknout) pravým( tlačítkem)?( myši)?|pravé tlačítko( myši)?", "right click"),
        ],
        tabs: [
            ("((otevři|otevřít) )?(nový panel|nov(á|ou) (kart|záložk)(a|u))", "new tab"), ("((otevři|otevřít) )?nové okno", "new window"), ("zavř(i|ít) ((tento|tuto|tuhle|aktuální) )?(panel|kartu|záložku)", "close tab"),
            ("(znovu otevři|obnov) (poslední )?(zavřen(ý|ou) )?(panel|kartu|záložku)", "reopen last tab"), ("((přejdi|přepni) na )?(další|následující) (panel|(kart|záložk)(a|u))", "next tab"), ("((přejdi|přepni|vrať se) na )?předchozí (panel|(kart|záložk)(a|u))", "previous tab"),
        ],
        down: "(scrolluj|skroluj|roluj|posuň|posuň se|sjeď|jeď)( stránku)? (dolů|níž|níže)|dolů", up: "(scrolluj|skroluj|roluj|posuň|posuň se|vyjeď|jeď)( stránku)? (nahoru|výš|výše)|nahoru",
        bottom: "(scrolluj|skroluj|sjeď|jeď|jdi|přejdi|posuň se) (na konec|úplně dolů|až dolů)( stránky)?|úplně dolů", top: "(scrolluj|skroluj|vyjeď|jeď|jdi|přejdi|vrať se|posuň se) (na začátek|úplně nahoru|až nahoru)( stránky)?|úplně nahoru",
        little: "(ještě )?(o )?(trochu|kousek|kousíček)", lot: "hodně|o hodně", more: "víc|více|dál", slowly: "pomalu",
        app: "aplikaci|appku|program|složku", article: "můj|moji|moje", vague: "nový|novou|nové|nějaký|nějakou|jiný|jinou|jiné|ten|tu|to|tento|tuto",
        task: "a|pak|potom|na|v|ve|do|s|se|z|ze|o|pro|při|že|aby|když|jestli",
        within: "na|v|ve", search: "hledej|vyhledej|najdi|hledat|vyhledat|najít", about: nil, type: nil,
        click: "klikni|kliknout|klepni|ťukni", press: "zmáčkni|stiskni|stisknout|zmáčknout", choose: "vyber|vybrat|zvol",
        on: "na|do", thing: "tlačítko|odkaz|panel|kartu|políčko|pole|ikonu|menu|možnost|klávesu",
        keys: [("šipk(a|u) dolů", "down"), ("šipk(a|u) nahoru", "up"), ("šipk(a|u) (doleva|vlevo)", "left"), ("šipk(a|u) (doprava|vpravo)", "right"), ("klávesa|klávesu|plus", ""), ("mezerník", "space")])

    static let sk = Commands(
        polite: "prosím|hej|ok|teraz|(môžeš|mohol by si|mohla by si)",
        whole: [
            ("(kopíruj|skopíruj|kopírovať|skopírovať)( to)?", "copy"), ("(vlož|prilep|vložiť|prilepiť)( to| sem)?", "paste"), ("vráť to( späť)?|odvolať akciu", "undo"), ("opakovať akciu|zopakuj akciu", "redo"),
            ("(vyber|označ|vybrať|označiť) všetko", "select all"), ("priblíž|zväčši|priblížiť|zväčšiť", "zoom in"), ("oddiaľ|zmenši|oddialiť|zmenšiť", "zoom out"), ("stránk(a|u) (dole|nadol)", "page down"), ("stránk(a|u) (hore|nahor)", "page up"),
            ("(ukáž|otvor|zobraz)( mi)?( moje)? (oznámenia|hlásenia|centrum oznámení|centrum hlásení)", "show my notifications"),
            ("znova|znovu|ešte|ešte raz|viac", "again"), ("ešte (trochu|kúsok)|trochu viac", "a little more"), ("pokračuj", "keep going"),
            ("(klikni|kliknúť)( sem| tu| tam| na to)?", "click"), ("dvojklik|(dvakrát klikni|klikni dvakrát)( sem)?", "double click"), ("(klikni|kliknúť) pravým( tlačidlom)?( myši)?|pravé tlačidlo( myši)?", "right click"),
        ],
        tabs: [
            ("((otvor|otvoriť) )?(nový panel|nov(á|ú) (kart|záložk)(a|u))", "new tab"), ("((otvor|otvoriť) )?nové okno", "new window"), ("(zavri|zatvor|zavrieť|zatvoriť) ((tento|túto|aktuálny|aktuálnu) )?(panel|kartu|záložku)", "close tab"),
            ("(znova otvor|obnov) (posledn(ý|ú) )?(zatvoren(ý|ú) )?(panel|kartu|záložku)", "reopen last tab"), ("((prejdi|prepni) na )?(ďalš(í|ia|iu)|nasledujúc(i|a|u)) (panel|(kart|záložk)(a|u))", "next tab"),
            ("((prejdi|prepni|vráť sa) na )?predchádzajúc(i|a|u) (panel|(kart|záložk)(a|u))", "previous tab"),
        ],
        down: "(scrolluj|skroluj|roluj|posuň|posuň sa|choď)( stránku)? (dole|nadol|nižšie)|dole|nadol", up: "(scrolluj|skroluj|roluj|posuň|posuň sa|choď)( stránku)? (hore|nahor|vyššie)|hore|nahor",
        bottom: "(scrolluj|skroluj|choď|prejdi|posuň sa) (na koniec|úplne dole|úplne nadol|až dole)( stránky)?|úplne dole", top: "(scrolluj|skroluj|choď|prejdi|vráť sa|posuň sa) (na začiatok|úplne hore|úplne nahor|až hore)( stránky)?|úplne hore",
        little: "(ešte )?(o )?(trochu|kúsok)", lot: "veľa|o veľa", more: "viac|ďalej", slowly: "pomaly",
        app: "aplikáciu|appku|program|priečinok", article: "môj|moju|moje", vague: "nový|novú|nové|nejaký|nejakú|iný|inú|iné|ten|tú|to|tento|túto",
        task: "a|potom|na|v|vo|do|s|so|z|zo|o|pre|pri|že|aby|keď|ak",
        within: "na|v|vo", search: "hľadaj|vyhľadaj|nájdi|hľadať|vyhľadať|nájsť", about: nil, type: nil,
        click: "klikni|kliknúť|ťukni", press: "stlač|stlačiť", choose: "vyber|vybrať|zvoľ",
        on: "na|do", thing: "tlačidlo|odkaz|panel|kartu|políčko|pole|ikonu|menu|možnosť|kláves",
        keys: [("šípk(a|u) (dole|nadol)", "down"), ("šípk(a|u) (hore|nahor)", "up"), ("šípk(a|u) (doľava|vľavo)", "left"), ("šípk(a|u) (doprava|vpravo)", "right"), ("kláves|plus", ""), ("medzerník|medzera", "space")])
}
