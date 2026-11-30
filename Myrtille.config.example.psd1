# =============================================================================
#  Myrtille / Relais — fichier de configuration (modèle)
# =============================================================================
#  1. Copiez ce fichier en « Myrtille.config.psd1 » à côté de Myrtille.ps1
#     (ou ailleurs, puis lancez le script avec -ConfigPath <chemin>).
#  2. Remplacez les valeurs d'exemple par celles de votre structure.
#  3. Ne versionnez JAMAIS Myrtille.config.psd1 : il contient vos jetons et secrets
#     (il est déjà listé dans .gitignore).
#
#  Format : fichier de données PowerShell (.psd1), lu avec Import-PowerShellDataFile.
#  Uniquement des valeurs littérales : textes entre guillemets, nombres,
#  $true / $false, listes @( ... ) et tables @{ ... }. Pas de variables ni de commandes.
#
#  Toute clé absente prend la valeur par défaut intégrée au script : vous pouvez
#  supprimer les lignes que vous ne changez pas. Seules les 4 clés GLPI marquées
#  [OBLIGATOIRE] doivent être présentes et non vides.
#
#  Enregistrez ce fichier en UTF-8 avec BOM pour que Windows PowerShell 5.1 lise
#  correctement les accents.
# =============================================================================
@{
    # -------------------------------------------------------------------------
    # GLPI
    # -------------------------------------------------------------------------
    # [OBLIGATOIRE] URL de l'API REST de GLPI (se termine par /apirest.php).
    GlpiApiUrl        = 'https://glpi.exemple.local/apirest.php'
    # [OBLIGATOIRE] Jeton d'application (Configuration > Générale > API > client API).
    GlpiAppToken      = 'VOTRE_APP_TOKEN'
    # [OBLIGATOIRE] Jeton API du compte GLPI principal (celui qui poste les suivis Myrtille).
    GlpiUserToken     = 'VOTRE_USER_TOKEN'
    # [OBLIGATOIRE] Jeton API du compte « aide » (GLPIaide), utilisé pour les suivis privés.
    GlpiAideToken     = 'VOTRE_USER_TOKEN_AIDE'
    # Id de la source de demande (requesttypes_id) posée sur un ticket une fois traité.
    # Les tickets ayant déjà cette source sont ignorés. Créez une source dédiée dans
    # GLPI (Configuration > Intitulés > Sources de la demande) et mettez son id ici.
    ProcessedMarker   = 8

    # -------------------------------------------------------------------------
    # Ollama (IA locale)
    # -------------------------------------------------------------------------
    # Adresse du serveur Ollama.
    OllamaUrl         = 'http://localhost:11434'
    # Modèle principal (agent). Doit être téléchargé : ollama pull <modèle>.
    AgentModel        = 'qwen3.5:9b'
    # Utilise l'appel d'outils natif d'Ollama ($false = mode texte de secours).
    UseNativeTools    = $true
    # Active le mode « réflexion » du modèle (plus lent).
    Think             = $false
    # Taille du contexte en tokens. 16384 suffit pour le prompt, les extraits et
    # plusieurs tours d'outils ; au-delà, le prefill ralentit surtout sans GPU.
    NumCtx            = 16384
    # Nombre maximal de tours d'outils par ticket.
    MaxToolRounds     = 15
    # Délai maximal d'un appel au modèle, en secondes.
    AgentTimeoutSec   = 1800000
    # Délais (s) des appels secondaires au modèle : reformulation en français,
    # classement ITIL, rédaction des fiches mémo. Augmentez-les sur une machine
    # sans GPU (ex. 9000 ou 90000) si le journal signale des dépassements de délai.
    RewriteTimeoutSec  = 90
    ClassifyTimeoutSec = 90
    MemoTimeoutSec     = 90

    # Modèle vision local pour lire les photos jointes ('' = désactivé).
    # Ex. : ollama pull qwen2.5vl:7b   (CPU, ~6-8 Go)
    VisionModel       = 'qwen2.5vl:7b'
    # Nombre maximal d'images analysées par ticket.
    MaxTicketImages   = 3
    # Nombre maximal de pièces jointes lues par ticket.
    MaxTicketFiles    = 4
    # Taille maximale d'une pièce jointe lue, en octets.
    MaxFileBytes      = 6000000
    # Nombre maximal de caractères extraits d'une pièce jointe.
    MaxFileChars      = 4000
    # Délai maximal d'un appel au modèle vision, en secondes.
    VisionTimeoutSec  = 18000

    # -------------------------------------------------------------------------
    # Recherche web (SearXNG local)
    # -------------------------------------------------------------------------
    # Active l'outil web_search / web_fetch.
    EnableWebSearch   = $true
    # URL de recherche de votre instance SearXNG (format JSON activé).
    SearxngUrl        = 'http://localhost:8888/search'
    # Nombre de résultats web retenus.
    WebResultsCount   = 4
    # Nombre maximal de caractères gardés par page web.
    WebPageMaxChars   = 2500
    # Nombre maximal de pages web ouvertes (clé réservée, non utilisée pour l'instant).
    WebPageMaxFetch   = 3
    # Langue des recherches.
    SearchLanguage    = 'fr'
    # Ajoute la liste des sources web consultées en fin de suivi.
    ShowSources       = $true

    # -------------------------------------------------------------------------
    # Fonctionnement
    # -------------------------------------------------------------------------
    # $true = simulation : rien n'est écrit dans GLPI. Passez à $false une fois testé.
    DryRun            = $true
    # $true = affiche prompts et réponses complètes dans la console.
    DevMode           = $false
    # Durée (minutes) pendant laquelle la liste des catégories ITIL est gardée en
    # mémoire. 0 = rechargée à chaque cycle (comportement historique) ; 10 à 30
    # évite une requête GLPI par cycle.
    ItilCategoryCacheMin = 0
    # Statuts GLPI des tickets à traiter : 1 = nouveau, 2 = en cours (attribué).
    # Ajoutez 2 si vos tickets passent « en cours » avant que Myrtille les voie.
    TicketStatuses    = @(1)
    # Intervalle entre deux cycles de lecture des tickets, en secondes.
    PollIntervalSec   = 30
    # Fichier journal.
    LogFile           = 'C:\Scripts\GLPI_Agent.log'
    # Fichier d'état ; son dossier accueille aussi les fichiers de travail
    # (registre, fiches mémo, index de documentation, exports).
    MemoryFile        = 'C:\Scripts\GLPI_LastTicket.txt'

    # -------------------------------------------------------------------------
    # Connaissances
    # -------------------------------------------------------------------------
    # Fiches mémo construites à partir des tickets résolus.
    EnableMemos           = $true
    # Base de connaissance GLPI (KnowbaseItem), en plus des fiches mémo.
    EnableGlpiKb          = $true
    # Nombre maximal d'articles GLPI proposés au modèle.
    GlpiKbMaxHits         = 4
    # Durée du cache du catalogue d'articles, en minutes.
    GlpiKbCacheMin        = 20
    # Nombre maximal d'articles chargés dans le catalogue.
    GlpiKbCatalogMax      = 2500
    # Catégorie de la base GLPI où sont publiées les fiches mémo (créée si absente).
    GlpiKbCategoryName    = 'Relais'
    # Commentaire de cette catégorie à sa création.
    GlpiKbCategoryComment = 'Fiches memo publiees par Myrtille'

    # Documentation interne : Word, PDF, Excel, PowerPoint, texte, images.
    EnableInternalDocs    = $true
    # Dossier de la documentation (sous-dossiers compris). Le script ne modifie pas ces fichiers.
    InternalDocsPath      = 'C:\Scripts\Docs'
    # Nombre maximal de documents proposés au modèle.
    DocsMaxHits           = 3
    # Longueur d'un extrait de document, en caractères.
    DocsExcerptChars      = 700
    # Caractères indexés par document.
    DocsIndexChars        = 5000
    # Nombre maximal de fichiers indexés.
    DocsMaxFiles          = 400

    # -------------------------------------------------------------------------
    # Votre organisation (formulations des prompts)
    # -------------------------------------------------------------------------
    # Type de structure, utilisé dans « Tu es un technicien informatique de <type> ».
    OrganisationType        = 'mairie'
    # Complément de « le support informatique … » dans la rédaction des fiches mémo.
    OrganisationDescription = "d'une mairie"
    # Expression régulière : étiquettes [entre crochets] du titre ignorées pour la
    # recherche web (insensible à la casse). '' = ne rien ignorer.
    SearchTitleTagIgnorePattern = '^(mairie|organisation|acc-|\d{4,})'
    # Expressions régulières retirées des signatures de mail avant analyse
    # (site web, nom de la structure…), insensibles à la casse.
    MailSignatureStripPatterns = @(
        '\bwww\.exemple\.fr\S*',
        'organisation exemple'
    )
    # Myrtille répond quand un technicien la mentionne dans un suivi.
    EnableMyrtilleMentions  = $true

    # -------------------------------------------------------------------------
    # Pré-classement ITIL (indices donnés au modèle avant classement)
    # -------------------------------------------------------------------------
    # Les chemins de catégories doivent exister dans VOTRE arbre ITIL GLPI.
    # Règles propres à votre structure, testées en premier, dans l'ordre.
    # Pattern = expression régulière (insensible à la casse), Category = chemin ITIL.
    ItilKeywordRules = @(
        # @{ Pattern = '\bmon-logiciel\b'; Category = 'Ordinateur > Applications > Mon logiciel' }
    )
    # $false = n'utiliser QUE les règles ci-dessus (désactive les règles intégrées,
    # pensées pour l'arbre de catégories de l'auteur : imprimantes, téléphone, réseau…).
    EnableBuiltinItilKeywordRules = $true
    # Motifs supplémentaires (expressions régulières) qui signalent un ticket
    # d'arrivée d'un agent, par ex. l'URL de votre formulaire d'arrivée.
    OnboardingExtraPatterns = @(
        'formulaire\.exemple\.fr/todos'
    )
    # Catégorie racine des applications xDemat / SPL ('' = désactivé).
    XdematRootPath   = 'Ordinateur > Applications > SPL'
    # Applications xDemat reconnues dans les tickets : Key = nom (commence par x),
    # Path = catégorie ITIL. Mettez @() si vous n'utilisez pas xDemat.
    XdematAppCatalog = @(
        @{ Key = 'xactes';       Path = 'Ordinateur > Applications > SPL > xActes' }
        @{ Key = 'xcadastre';    Path = 'Ordinateur > Applications > SPL > xCadastre' }
        @{ Key = 'xcesar';       Path = 'Ordinateur > Applications > SPL > xCesar' }
        @{ Key = 'xcontact';     Path = 'Ordinateur > Applications > SPL > xContact' }
        @{ Key = 'xconvoc';      Path = 'Ordinateur > Applications > SPL > xConvoc' }
        @{ Key = 'xelec';        Path = 'Ordinateur > Applications > SPL > xElec' }
        @{ Key = 'xenquetes';    Path = 'Ordinateur > Applications > SPL > xEnquetes' }
        @{ Key = 'xfluco';       Path = 'Ordinateur > Applications > SPL > xFluco' }
        @{ Key = 'xmanager';     Path = 'Ordinateur > Applications > SPL > xManager' }
        @{ Key = 'xmarches';     Path = 'Ordinateur > Applications > SPL > xMarches' }
        @{ Key = 'xparaph';      Path = 'Ordinateur > Applications > SPL > Xparaph' }
        @{ Key = 'xpostit';      Path = 'Ordinateur > Applications > SPL > xPostit' }
        @{ Key = 'xrecensement'; Path = 'Ordinateur > Applications > SPL > xRecensement' }
        @{ Key = 'xsip';         Path = 'Ordinateur > Applications > SPL > xSip' }
        @{ Key = 'xsms';         Path = 'Ordinateur > Applications > SPL > xSms' }
        @{ Key = 'xfactures';    Path = 'Ordinateur > Applications > SPL > xFactures' }
        @{ Key = 'xurba';        Path = 'Ordinateur > Applications > SPL > xUrba' }
        @{ Key = 'xwork';        Path = 'Ordinateur > Applications > SPL > xWork' }
    )

    # -------------------------------------------------------------------------
    # Office 365 / Microsoft Graph — agendas des techniciens
    # -------------------------------------------------------------------------
    # Entra ID > Inscription d'application > secret client.
    # Permissions *application* (consentement admin) : Calendars.Read, Calendars.ReadWrite.
    EnableCalendar      = $false
    # Id du locataire Entra ID.
    GraphTenantId       = '00000000-0000-0000-0000-000000000000'
    # Id de l'application Entra ID.
    GraphClientId       = '00000000-0000-0000-0000-000000000000'
    # Secret client de l'application. Ne le partagez jamais.
    GraphClientSecret   = 'VOTRE_SECRET_CLIENT'
    # Boîte qui envoie les invitations (compte de Myrtille).
    GraphOrganizerUpn   = 'assistant@exemple.fr'
    # Techniciens dont les agendas sont consultés.
    GraphTechUpns       = @(
        'technicien.un@exemple.fr',
        'technicien.deux@exemple.fr'
    )
    # Fuseau horaire Windows (Romance Standard Time = Paris).
    GraphTimezone       = 'Romance Standard Time'
    # Durée d'un rendez-vous, en minutes.
    GraphSlotMinutes    = 60
    # Temps de préparation ajouté avant un rendez-vous de mise à disposition de matériel
    # (vidéoprojecteur…), en minutes (borné entre 15 et 30).
    GraphSetupMinutes   = 15
    # Nombre de jours regardés pour proposer un créneau.
    GraphDaysAhead      = 10
    # Nombre maximal de créneaux proposés.
    GraphMaxSlots       = 4
    # Plages horaires de travail (HH:mm).
    GraphMorningStart   = '08:30'
    GraphMorningEnd     = '12:00'
    GraphAfternoonStart = '13:30'
    GraphAfternoonEnd   = '17:00'

    # -------------------------------------------------------------------------
    # Teams — chat de l'équipe
    # -------------------------------------------------------------------------
    # Il faut un compte Office pour Myrtille, avec une licence Teams.
    # Le secret d'application ne peut PAS envoyer de message (interdit par Graph).
    # Sur l'appli Entra : flux clients publics = Oui, permissions déléguées
    # Chat.ReadWrite + User.Read + offline_access, consentement admin.
    # Puis une fois : .\Myrtille.ps1 -TeamsLogin  (avec le compte de Myrtille).
    EnableTeams       = $false
    # Adresse du compte Office de Myrtille.
    MyrtilleMail      = 'assistant@exemple.fr'
    # Techniciens autorisés à donner des ordres à Myrtille dans Teams.
    TeamsAllowedMails = @(
        'technicien.un@exemple.fr',
        'technicien.deux@exemple.fr'
    )
    # Nom GLPI d'un technicien quand son mail GLPI n'est pas son mail Teams.
    # Clé = adresse Teams (celle de TeamsAllowedMails). Valeur = nom dans GLPI.
    TeamsGlpiNames    = @{
        'technicien.un@exemple.fr' = 'Prenom NOM'
    }
}
