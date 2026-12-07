-- Projecteur Hisense C3 ULTRA - modele simple (niveau etudiant) - 3ds Max 2025
-- Dimensions reelles : largeur 27.1 cm  x  profondeur 24.5 cm  x  hauteur 27.9 cm
-- Composants : base + plateau tournant, support en U (2 bras), corps, face avant noire,
--              objectif (bague, barillet, verre ambre, lentille bleue), logo, capteurs,
--              grilles haut-parleurs, ports + grille d'aeration arriere, disque sur le dessus.
-- Installation : Scripting > Run Script...  (ou glisser le fichier dans la fenetre 3ds Max)
--                puis File > Save As... pour obtenir le .max

(
    units.DisplayType = #Metric
    units.MetricType = #Centimeters

    -- ===== Dimensions (cm) =====
    local W = 27.1          -- largeur totale (base)
    local D = 24.5          -- profondeur totale (base)
    local H = 27.9          -- hauteur totale
    local baseH = 2.4       -- epaisseur de la base

    local bodyW = 21.0
    local bodyD = 19.5
    local bodyH = 17.5
    local bodyY = 1.0       -- decalage Y du corps
    local bodyZ0 = H - bodyH

    -- ===== Couleurs =====
    local bodyC  = color 172 164 152     -- gris champagne
    local baseC  = color 150 142 130
    local armC   = color 185 178 166
    local blackC = color 15 15 18
    local darkC  = color 55 55 60
    local grilleC = color 108 103 95
    local ringC  = color 200 195 185
    local amberC = color 235 150 30
    local blueC  = color 25 40 110
    local usbC   = color 30 90 220

    fn getLayer nm =
    (
        local l = LayerManager.getLayerFromName nm
        if l == undefined do l = LayerManager.newLayerFromName nm
        l
    )

    fn fin o nm col lay =
    (
        o.name = nm
        o.wirecolor = col
        o.material = StandardMaterial diffuse:col name:(nm + "_mat")
        convertToPoly o
        (getLayer lay).addNode o
        o
    )

    -- cylindre dirige vers l'avant (-Y)
    fn cylFront nm r h x y z col lay =
    (
        local c = Cylinder radius:r height:h sides:48 pos:[x, y, z]
        c.rotation = (eulerAngles 90 0 0)
        fin c nm col lay
    )

    local root = Dummy boxsize:[2, 2, 2] pos:[0, 0, 0]
    root.name = "Projecteur_ROOT"

    -- ===== BASE =====
    local baseM = ChamferBox width:W length:D height:baseH fillet:0.9 filletsegs:2 pos:[0, 0, 0]
    fin baseM "Base" baseC "01_Base"

    local disc = Cylinder radius:7.2 height:0.25 sides:48 pos:[0, 0, baseH - 0.1]
    fin disc "Plateau_Tournant" darkC "01_Base"

    local infin = ChamferBox width:5.0 length:2.2 height:0.12 fillet:0.05 pos:[0, 0, baseH + 0.14]
    fin infin "Plaque_Centrale" ringC "01_Base"

    local led = Box width:1.6 length:0.12 height:0.4 pos:[8.0, -D / 2.0 - 0.02, 1.2]
    fin led "Voyant_Base" (color 235 235 240) "01_Base"

    -- ===== SUPPORT en U : deux bras lateraux =====
    local armTop = 23.0
    for s in #(-1, 1) do
    (
        local arm = ChamferBox width:1.4 length:3.4 height:(armTop - baseH + 0.2) fillet:0.4 filletsegs:2 pos:[s * 11.5, 2.0, baseH - 0.2]
        fin arm (if s < 0 then "Bras_Gauche" else "Bras_Droit") armC "02_Support"
    )

    -- ===== CORPS =====
    local body = ChamferBox width:bodyW length:bodyD height:bodyH fillet:1.2 filletsegs:3 pos:[0, bodyY, bodyZ0]
    fin body "Corps" bodyC "03_Corps"

    -- disque sur le dessus
    local topR = Cylinder radius:3.2 height:0.08 sides:48 pos:[0, 2.5, H - 0.04]
    fin topR "Disque_Dessus" ringC "03_Corps"
    local topI = Cylinder radius:2.8 height:0.1 sides:48 pos:[0, 2.5, H - 0.04]
    fin topI "Disque_Dessus_Int" bodyC "03_Corps"

    -- grilles haut-parleurs (cotes)
    for s in #(-1, 1) do
    (
        local gr = Box width:0.12 length:15.5 height:11.5 pos:[s * (bodyW / 2.0 + 0.05), bodyY + 0.3, bodyZ0 + 3.0]
        fin gr (if s < 0 then "Grille_Gauche" else "Grille_Droite") grilleC "03_Corps"
    )

    -- ===== FACE AVANT noire + OBJECTIF =====
    local frontY = bodyY - bodyD / 2.0 - 0.11
    local panelZ = bodyZ0 + bodyH / 2.0
    local panel = Box width:17.8 length:0.12 height:14.4 pos:[0, frontY + 0.05, panelZ - 7.2]
    fin panel "Face_Avant_Noire" blackC "04_Objectif"

    local lx = -2.8
    cylFront "Objectif_Bague" 5.6 0.4 lx frontY panelZ ringC "04_Objectif"
    cylFront "Objectif_Anneau_Noir" 5.0 0.5 lx frontY panelZ blackC "04_Objectif"
    cylFront "Objectif_Barillet" 4.2 1.4 lx frontY panelZ darkC "04_Objectif"
    cylFront "Objectif_Verre_Ambre" 2.6 1.6 lx frontY panelZ amberC "04_Objectif"
    cylFront "Objectif_Lentille" 1.4 1.9 lx frontY panelZ blueC "04_Objectif"

    local logo = Text text:"Hisense" size:0.9 alignment:2
    addModifier logo (Extrude amount:0.05)
    fin logo "Logo_Hisense" (color 240 240 240) "04_Objectif"
    logo.rotation = (eulerAngles 90 0 0)
    logo.pos = [4.8, frontY - 0.02, panelZ + 3.4]

    cylFront "Capteur_1" 0.55 0.15 4.8 frontY (panelZ + 1.0) grilleC "04_Objectif"
    local cap2 = Box width:1.2 length:0.15 height:0.7 pos:[6.8, frontY - 0.02, panelZ + 0.65]
    fin cap2 "Capteur_2" grilleC "04_Objectif"

    local label = Box width:4.0 length:0.1 height:0.7 pos:[4.8, frontY - 0.02, panelZ - 5.8]
    fin label "Etiquette_Devialet" (color 120 120 125) "04_Objectif"

    -- ===== ARRIERE : ports + grille d'aeration =====
    local backY = bodyY + bodyD / 2.0
    local portZ = H - 3.0

    local backPanel = Box width:16.5 length:0.12 height:11.2 pos:[0, backY + 0.05, bodyZ0 + 1.9]
    fin backPanel "Grille_Arriere" blackC "05_Arriere"

    for k = 0 to 13 do
    (
        local rib = Box width:15.8 length:0.06 height:0.28 pos:[0, backY + 0.12, bodyZ0 + 2.3 + k * 0.76]
        fin rib ("Grille_Arriere_Lame_" + (k as string)) (color 70 70 75) "05_Arriere"
    )

    local dc = Cylinder radius:0.5 height:0.15 sides:20 pos:[-8.0, backY + 0.14, portZ]
    dc.rotation = (eulerAngles -90 0 0)
    fin dc "Port_Alim" darkC "05_Arriere"

    local px = #(-6.0, -4.2, -2.2, -0.2, 1.8)
    local pw = #(0.9, 0.9, 1.5, 1.5, 0.9)
    local pc = #(usbC, usbC, darkC, darkC, darkC)
    local pn = #("Port_USB_1", "Port_USB_2", "Port_HDMI_1", "Port_HDMI_2", "Port_USB_3")
    for k = 1 to 5 do
    (
        local pt = Box width:pw[k] length:0.16 height:0.55 pos:[px[k], backY + 0.08, portZ - 0.27]
        fin pt pn[k] pc[k] "05_Arriere"
    )

    -- ===== Liaison a la racine =====
    for o in objects do
    (
        if o != root and o.parent == undefined do o.parent = root
    )

    select objects
    max zoomext sel all
    clearSelection()
    format "Projecteur Hisense C3 ULTRA cree (objets : %).\n" objects.count
)
