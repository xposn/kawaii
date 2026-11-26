local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local CFG = {
    toggleKey = 0x2D,
    root = "kawaii",
    dir = "kawaii",
    title = { "kawaii", "hub" },
    intro = true,
}

local THEME = "cat"
local LAYOUT = "classic"

local S = { running = true, conns = {}, flags = {}, startedAt = os.clock(), renderHooks = {}, stopHooks = {} }
local Lib = { flags = S.flags, running = true, config = CFG, state = S }

local function now() return os.clock() end

local function ensureDir()
    pcall(function()
        if not isfolder(CFG.root) then makefolder(CFG.root) end
        if CFG.dir ~= CFG.root and not isfolder(CFG.dir) then makefolder(CFG.dir) end
    end)
end

local function fire(cb, ...)
    if not cb then return end
    local ok, err = pcall(cb, ...)
    if not ok then print("[kawaii] callback error: " .. tostring(err)) end
end

local UI = {
    items = {}, buttons = {}, widgets = {}, tabs = {}, binds = {}, hide = {},
    x = 240, y = 120, open = true, moved = true, tab = nil,
    focus = nil, pop = nil, listen = nil, slide = nil, confirm = nil,
    listenHeld = {}, prevToggle = false, pox = 0, poy = 0, kpx = 0, kpy = 0, wx = 20, wy = 14, kx = 16, ky = 320,
}
S.ui = UI

local BUILD = { tab = nil, grp = nil }

local function C(r, g, b) return Color3.fromRGB(r, g, b) end

local THEMES = {
    cat = {
        mascot = "cat", mark = "heart", toggle = "mark", tabs = "pill", face = "(=^.^=)", idle = "nya~", cry = "nyaaa~",
        col = {
            ink = C(9, 9, 11), panel = C(16, 15, 19), edge = C(40, 34, 44), rim = C(92, 56, 76),
            rowHover = C(25, 22, 29), rowSel = C(46, 26, 39),
            pink = C(255, 143, 193), pinkSoft = C(255, 190, 220), pinkDim = C(128, 78, 102),
            lav = C(186, 160, 255), mint = C(150, 235, 200), sky = C(150, 196, 255),
            bright = C(246, 238, 244), text = C(214, 204, 214), dim = C(120, 110, 126), off = C(58, 48, 58),
            warn = C(255, 214, 140), bad = C(255, 120, 140),
            onAccent = C(9, 9, 11), catBody = C(9, 9, 11), catEye = C(255, 190, 220), catPupil = C(9, 9, 11), cheek = C(128, 78, 102),
        },
    },
    bunny = {
        mascot = "bunny", mark = "heart", toggle = "switch", tabs = "pill", face = "(o^.^o)", idle = "pyon~", cry = "pyon pyon~",
        col = {
            ink = C(255, 243, 248), panel = C(255, 252, 253), edge = C(242, 208, 222), rim = C(232, 140, 180),
            rowHover = C(253, 238, 245), rowSel = C(255, 224, 236),
            pink = C(240, 120, 170), pinkSoft = C(222, 86, 140), pinkDim = C(240, 170, 200),
            lav = C(150, 120, 220), mint = C(60, 168, 126), sky = C(90, 150, 230),
            bright = C(62, 38, 52), text = C(108, 76, 92), dim = C(172, 138, 154), off = C(232, 212, 222),
            warn = C(200, 136, 44), bad = C(222, 70, 100),
            onAccent = C(255, 255, 255), catBody = C(255, 253, 254), catEye = C(96, 64, 82), catPupil = C(255, 255, 255), cheek = C(255, 170, 200), dot = C(255, 236, 244),
        },
    },
    bear = {
        mascot = "bear", mark = "star", toggle = "mark", tabs = "pill", face = "(*o.o*)", idle = "kuma~", cry = "kuma kuma~",
        col = {
            ink = C(14, 11, 9), panel = C(23, 19, 16), edge = C(50, 41, 34), rim = C(124, 88, 56),
            rowHover = C(31, 26, 22), rowSel = C(54, 39, 24),
            pink = C(255, 196, 120), pinkSoft = C(255, 224, 176), pinkDim = C(142, 104, 64),
            lav = C(255, 170, 190), mint = C(170, 230, 170), sky = C(150, 196, 255),
            bright = C(250, 242, 232), text = C(224, 212, 198), dim = C(132, 118, 104), off = C(64, 53, 44),
            warn = C(255, 214, 140), bad = C(255, 120, 130),
            onAccent = C(14, 11, 9), catBody = C(122, 86, 58), catEye = C(38, 26, 18), catPupil = C(255, 240, 220), cheek = C(232, 150, 130), muzzle = C(238, 208, 172), nose = C(38, 26, 18),
        },
    },
    frog = {
        mascot = "frog", mark = "heart", toggle = "check", tabs = "pill", face = "( o_o )", idle = "kero~", cry = "kero kero~",
        col = {
            ink = C(10, 13, 11), panel = C(17, 21, 18), edge = C(36, 46, 40), rim = C(64, 110, 88),
            rowHover = C(23, 29, 25), rowSel = C(26, 44, 36),
            pink = C(150, 235, 200), pinkSoft = C(196, 246, 224), pinkDim = C(74, 122, 102),
            lav = C(255, 170, 205), mint = C(170, 240, 170), sky = C(150, 196, 255),
            bright = C(238, 246, 240), text = C(204, 216, 208), dim = C(110, 126, 116), off = C(46, 58, 50),
            warn = C(255, 214, 140), bad = C(255, 120, 140),
            onAccent = C(10, 13, 11), catBody = C(44, 92, 68), catEye = C(226, 250, 238), catPupil = C(10, 13, 11), cheek = C(255, 150, 190), muzzle = C(150, 214, 176),
        },
    },
    fox = {
        mascot = "fox", mark = "heart", toggle = "switch", tabs = "pill", face = "(=^w^=)", idle = "kon~", cry = "kon kon~",
        col = {
            ink = C(12, 10, 14), panel = C(20, 17, 22), edge = C(46, 38, 48), rim = C(150, 84, 50),
            rowHover = C(28, 24, 31), rowSel = C(54, 34, 26),
            pink = C(255, 158, 100), pinkSoft = C(255, 204, 166), pinkDim = C(140, 86, 58),
            lav = C(186, 160, 255), mint = C(150, 235, 200), sky = C(150, 196, 255),
            bright = C(248, 240, 236), text = C(218, 206, 204), dim = C(124, 112, 118), off = C(60, 50, 54),
            warn = C(255, 214, 140), bad = C(255, 110, 130),
            onAccent = C(12, 10, 14), catBody = C(232, 128, 64), catEye = C(40, 24, 20), catPupil = C(255, 255, 255), cheek = C(255, 236, 220), muzzle = C(255, 244, 234),
        },
    },
    panda = {
        mascot = "panda", mark = "heart", toggle = "check", tabs = "pill", face = "(@^.^@)", idle = "nom~", cry = "nom nom~",
        col = {
            ink = C(10, 11, 12), panel = C(18, 19, 21), edge = C(42, 45, 48), rim = C(96, 104, 108),
            rowHover = C(26, 28, 30), rowSel = C(32, 44, 34),
            pink = C(168, 224, 150), pinkSoft = C(208, 240, 196), pinkDim = C(88, 122, 80),
            lav = C(255, 170, 200), mint = C(150, 235, 200), sky = C(150, 196, 255),
            bright = C(244, 246, 244), text = C(210, 214, 212), dim = C(118, 124, 122), off = C(52, 56, 58),
            warn = C(255, 214, 140), bad = C(255, 120, 140),
            onAccent = C(10, 11, 12), catBody = C(246, 246, 244), catEye = C(255, 255, 255), catPupil = C(12, 12, 14), cheek = C(255, 170, 190),
            patch = C(22, 22, 26), paw = C(22, 22, 26), nose = C(22, 22, 26),
        },
    },
    penguin = {
        mascot = "penguin", mark = "star", toggle = "mark", tabs = "pill", face = "( ^v^ )", idle = "noot~", cry = "noot noot~",
        col = {
            ink = C(9, 12, 20), panel = C(15, 20, 32), edge = C(34, 44, 66), rim = C(72, 112, 172),
            rowHover = C(21, 28, 44), rowSel = C(26, 40, 68),
            pink = C(140, 200, 255), pinkSoft = C(198, 228, 255), pinkDim = C(70, 104, 150),
            lav = C(255, 170, 205), mint = C(150, 235, 200), sky = C(186, 160, 255),
            bright = C(240, 246, 255), text = C(204, 214, 230), dim = C(108, 120, 144), off = C(44, 54, 76),
            warn = C(255, 214, 140), bad = C(255, 120, 140),
            onAccent = C(9, 12, 20), catBody = C(26, 34, 58), catEye = C(20, 26, 44), catPupil = C(255, 255, 255), cheek = C(255, 170, 200),
            muzzle = C(244, 248, 255), nose = C(255, 176, 80),
        },
    },
    chick = {
        mascot = "chick", mark = "heart", toggle = "switch", tabs = "pill", face = "(o'v'o)", idle = "piyo~", cry = "piyo piyo~",
        col = {
            ink = C(255, 250, 232), panel = C(255, 253, 244), edge = C(240, 224, 180), rim = C(232, 180, 70),
            rowHover = C(253, 244, 220), rowSel = C(255, 236, 190),
            pink = C(240, 170, 40), pinkSoft = C(206, 132, 16), pinkDim = C(244, 206, 130),
            lav = C(150, 120, 220), mint = C(60, 168, 126), sky = C(90, 150, 230),
            bright = C(64, 48, 28), text = C(108, 88, 60), dim = C(176, 156, 124), off = C(236, 224, 198),
            warn = C(200, 120, 40), bad = C(222, 70, 100),
            onAccent = C(255, 255, 255), catBody = C(255, 218, 96), catEye = C(64, 48, 28), catPupil = C(255, 255, 255), cheek = C(255, 160, 170), dot = C(255, 246, 220),
            nose = C(240, 130, 40),
        },
    },
    warm = {
        mascot = "girl", mark = "heart", toggle = "mark", tabs = "pill", face = "(^-^)", idle = "hi~", cry = "hey you~!",
        col = {
            ink = C(17, 13, 13), panel = C(26, 20, 20), edge = C(58, 44, 43), rim = C(140, 88, 84),
            rowHover = C(35, 27, 27), rowSel = C(64, 40, 40),
            pink = C(236, 158, 138), pinkSoft = C(250, 216, 198), pinkDim = C(130, 84, 76),
            lav = C(244, 204, 150), mint = C(176, 222, 172), sky = C(214, 176, 164),
            bright = C(252, 242, 232), text = C(228, 212, 202), dim = C(138, 118, 112), off = C(68, 52, 51),
            warn = C(255, 214, 140), bad = C(255, 110, 120),
            onAccent = C(17, 13, 13), catBody = C(155, 84, 88), catEye = C(15, 16, 17), catPupil = C(15, 16, 17), cheek = C(233, 152, 133),
            vein = C(226, 44, 76),
        },
    },
}
local T, COL = {}, {}
local THEME_ORDER = { "cat", "bunny", "bear", "frog", "fox", "panda", "penguin", "chick", "warm" }
S.colors = COL
Lib.colors = COL
Lib.theme = T
Lib.themes = THEME_ORDER

local function applyTheme(name)
    if not THEMES[name] then name = "cat" end
    local th = THEMES[name]
    for k in pairs(COL) do COL[k] = nil end
    for k, v in pairs(th.col) do COL[k] = v end
    T.mascot, T.mark, T.toggle, T.tabs, T.face = th.mascot, th.mark, th.toggle, th.tabs, th.face
    T.idle, T.cry = th.idle, th.cry
    T.name = name
    S.theme = name
end
applyTheme(THEME)

local function loadSaved()
    local ok, saved = pcall(readfile, CFG.dir .. "/theme.txt")
    local old = { noir = "cat", sakura = "bunny", anime = "warm" }
    if ok and type(saved) == "string" then saved = old[saved] or saved end
    if ok and type(saved) == "string" and THEMES[saved] then THEME = saved end
end

local PASTEL = {
    { "pink", 255, 143, 193 }, { "rose", 255, 190, 220 }, { "lavender", 186, 160, 255 }, { "mint", 150, 235, 200 },
    { "sky", 150, 196, 255 }, { "peach", 255, 214, 140 }, { "berry", 255, 120, 140 }, { "cream", 246, 238, 244 },
}

local LAYOUTS = {
    classic = { w = 440, cols = 2, tabs = "top" },
    sidebar = { w = 548, cols = 2, tabs = "side", side = 96 },
    compact = { w = 240, cols = 1, tabs = "pager" },
    wide = { w = 648, cols = 3, tabs = "header" },
}
local WIN_H = 200
local PAD = 12
local GAP = 8
local SUB_H = 24
local CHAR_W = 7
local LAY, WIN_W, COLS, BODY_X, COL_W, TAB_Y, BODY_Y

local function applyLayout(name)
    if not LAYOUTS[name] then name = "classic" end
    LAYOUT = name
    LAY = LAYOUTS[name]
    S.layout = name
    WIN_W = LAY.w
    COLS = LAY.cols
    BODY_X = LAY.tabs == "side" and (PAD + LAY.side + GAP) or PAD
    COL_W = math.floor((WIN_W - BODY_X - PAD - GAP * (COLS - 1)) / COLS)
    TAB_Y = LAY.tabs == "header" and 6 or 36
    BODY_Y = (LAY.tabs == "top" or LAY.tabs == "pager") and 64 or 36
end
applyLayout(LAYOUT)

local VKNAME = {
    [0x02] = "mouse2", [0x04] = "mouse3", [0x05] = "mouse4", [0x06] = "mouse5",
    [0x09] = "tab", [0x10] = "shift", [0x11] = "ctrl", [0x12] = "alt", [0x14] = "caps",
    [0x1B] = "esc", [0x20] = "space", [0x21] = "pgup", [0x22] = "pgdn", [0x23] = "end", [0x24] = "home",
    [0x25] = "left", [0x26] = "up", [0x27] = "right", [0x28] = "down",
    [0x2D] = "ins", [0x2E] = "del", [0xC0] = "`",
}
for c = 0x41, 0x5A do VKNAME[c] = string.lower(string.char(c)) end
for c = 0x30, 0x39 do VKNAME[c] = string.char(c) end
for i = 1, 10 do VKNAME[0x6F + i] = "f" .. i end
local VKLIST = {}
for vk in pairs(VKNAME) do VKLIST[#VKLIST + 1] = vk end
table.sort(VKLIST)

local function keyName(vk)
    if not vk or vk == 0 then return "none" end
    return VKNAME[vk] or string.format("0x%02X", vk)
end

local function reg(d, it)
    d.Transparency = 1
    d.Visible = false
    it.d = d
    it.show = true
    it.vis = false
    it.placed = false
    it.tab = BUILD.tab
    it.grp = BUILD.grp
    UI.items[#UI.items + 1] = it
    return it
end

local function mkSquare(rx, ry, w, h, color, z)
    local d = Drawing.new("Square")
    d.Filled = true
    d.Color = color
    d.Size = Vector2.new(w, h)
    d.ZIndex = z or 50
    return reg(d, { rx = rx, ry = ry, w = w, h = h, color = color })
end

local function mkCircle(rx, ry, r, color, z)
    local d = Drawing.new("Circle")
    d.Filled = true
    d.Color = color
    d.Radius = r
    d.NumSides = 14
    d.ZIndex = z or 55
    return reg(d, { rx = rx, ry = ry, color = color })
end

local function mkTri(ax, ay, bx, by, cx, cy, color, z)
    local d = Drawing.new("Triangle")
    d.Filled = true
    d.Color = color
    d.ZIndex = z or 50
    return reg(d, { tri = { ax, ay, bx, by, cx, cy }, color = color })
end

local function mkLine(ax, ay, bx, by, color, z)
    local d = Drawing.new("Line")
    d.Color = color
    d.Thickness = 1
    d.ZIndex = z or 57
    return reg(d, { line = { ax, ay, bx, by }, color = color })
end

local NUDGE = {}
for ch in string.gmatch("#%<@MTVWY_mw~", ".") do NUDGE[ch] = 1 end
for ch in string.gmatch("!\"'().:I[]`ilt|", ".") do NUDGE[ch] = -1 end
local function nudgeOf(s)
    return NUDGE[string.sub(s, 1, 1)] or 0
end

local function mkText(rx, ry, text, color, opts)
    local d = Drawing.new("Text")
    d.Text = text
    d.Size = opts and opts.size or 13
    d.Font = opts and opts.font or (Drawing.Fonts and Drawing.Fonts.UI or 0)
    d.Color = color
    d.Outline = false
    d.Center = false
    d.ZIndex = opts and opts.z or 58
    local nd = nudgeOf(text)
    return reg(d, { rx = rx + nd, ry = ry, color = color, text = text, nudge = nd })
end

local function setText(it, s)
    if it.text ~= s then
        it.text = s
        it.d.Text = s
        local nd = nudgeOf(s)
        if nd ~= it.nudge then
            it.rx = it.rx + nd - it.nudge
            it.nudge = nd
            it.placed = false
        end
    end
end

local function setColor(it, c)
    if it.color ~= c then
        it.color = c
        it.d.Color = c
    end
end

local function setShow(it, b)
    it.show = b
end

local function setSize(it, w, h)
    if it.w ~= w or it.h ~= h then
        it.w, it.h = w, h
        it.d.Size = Vector2.new(w, h)
    end
end

local function setPos(it, rx, ry)
    if it.rx ~= rx or it.ry ~= ry then
        it.rx, it.ry = rx, ry
        it.placed = false
    end
end

local function setRight(it, right, s)
    setText(it, s)
    setPos(it, right - #s * CHAR_W, it.ry)
end

local function fit(s, px)
    s = tostring(s)
    local n = math.floor(px / CHAR_W)
    if #s <= n then return s end
    return string.sub(s, 1, math.max(1, n - 2)) .. ".."
end

local function mkHeartShape(cx, cy, r, color, z)
    local h = {}
    h[1] = mkCircle(cx - r, cy, r, color, z)
    h[2] = mkCircle(cx + r, cy, r, color, z)
    h[3] = mkTri(cx - 2 * r, cy + r * 0.35, cx + 2 * r, cy + r * 0.35, cx, cy + r * 2.5, color, z)
    return h
end

local STAR_RUNS = {
    { 4, 0, 1 }, { 4, 1, 1 }, { 3, 2, 3 }, { 0, 3, 9 }, { 1, 4, 7 }, { 2, 5, 5 }, { 2, 6, 5 },
    { 1, 7, 3 }, { 5, 7, 3 }, { 1, 8, 1 }, { 7, 8, 1 },
}

local function mkStarShape(cx, cy, r, color, z)
    local ox = math.floor(cx + 0.5) - 4
    local oy = math.floor(cy + r * 0.75 + 0.5) - 4
    local h = {}
    for i = 1, #STAR_RUNS do
        local run = STAR_RUNS[i]
        h[i] = mkSquare(ox + run[1], oy + run[2], run[3], 1, color, z)
    end
    return h
end

local function mkMark(cx, cy, r, color, z)
    if T.mark == "star" then return mkStarShape(cx, cy, r, color, z) end
    return mkHeartShape(cx, cy, r, color, z)
end

local function setHeart(h, show, color)
    for i = 1, #h do
        setShow(h[i], show)
        if color then setColor(h[i], color) end
    end
end

local function mkSparkle(cx, cy, s, color)
    return { mkLine(cx - s, cy, cx + s + 1, cy, color, 57), mkLine(cx, cy - s, cx, cy + s + 1, color, 57), phase = cx * 0.37 }
end

local function notch(rx, ry, w, h, color, z)
    return {
        mkSquare(rx, ry, 1, 1, color, z),
        mkSquare(rx + w - 1, ry, 1, 1, color, z),
        mkSquare(rx, ry + h - 1, 1, 1, color, z),
        mkSquare(rx + w - 1, ry + h - 1, 1, 1, color, z),
    }
end

local function stepped(rx, ry, w, h, color, z)
    return {
        mkSquare(rx + 2, ry, w - 4, h, color, z),
        mkSquare(rx, ry + 2, w, h - 4, color, z),
        mkSquare(rx + 1, ry + 1, w - 2, h - 2, color, z),
    }
end

local function setStepped(p, w, h)
    setSize(p[1], w - 4, h)
    setSize(p[2], w, h - 4)
    setSize(p[3], w - 2, h - 2)
end

local function spriteRects(rows, solid)
    local out, open = {}, {}
    for y = 1, #rows do
        local row = rows[y]
        local n = #row
        local nextOpen = {}
        local x = 1
        while x <= n do
            local ch = string.sub(row, x, x)
            if ch == "." then
                x = x + 1
            else
                local e = x
                while e < n do
                    local nx = string.sub(row, e + 1, e + 1)
                    if nx == "." or (not solid and nx ~= ch) then break end
                    e = e + 1
                end
                local id = x .. ":" .. e .. ":" .. (solid and "" or ch)
                local r = open[id]
                if r then
                    r.h = r.h + 1
                else
                    r = { x = x - 1, y = y - 1, w = e - x + 1, h = 1, ch = ch }
                    out[#out + 1] = r
                end
                nextOpen[id] = r
                x = e + 1
            end
        end
        open = nextOpen
    end
    return out
end

local function mkSprite(sp, ox, oy, zRim, zFill)
    local s = sp.scale
    local items = {}
    if zRim then
        local edge = spriteRects(sp.rows, true)
        for i = 1, #edge do
            local r = edge[i]
            mkSquare(ox + r.x * s - 1, oy + r.y * s - 1, r.w * s + 2, r.h * s + 2, sp.rim or COL.rim, zRim)
        end
    end
    local fill = spriteRects(sp.rows, false)
    for i = 1, #fill do
        local r = fill[i]
        items[i] = mkSquare(ox + r.x * s, oy + r.y * s, r.w * s, r.h * s, sp.pal and sp.pal[r.ch] or COL[sp.key[r.ch]] or COL.catBody, zFill)
    end
    return items
end

local function panelBox(x, y, w, h)
    local box = { x = x, y = y, w = w }
    box.edge = mkSquare(x, y, w, h, COL.edge, 51)
    box.fill = mkSquare(x + 1, y + 1, w - 2, h - 2, COL.panel, 52)
    box.n = notch(x, y, w, h, COL.ink, 53)
    return box
end

local function setBoxH(box, h)
    setSize(box.edge, box.w, h)
    setSize(box.fill, box.w - 2, h - 2)
    setPos(box.n[3], box.x, box.y + h - 1)
    setPos(box.n[4], box.x + box.w - 1, box.y + h - 1)
end

local function addButton(b)
    if b.on == nil then b.on = true end
    b.tab = BUILD.tab
    UI.buttons[#UI.buttons + 1] = b
    return b
end

local function pill(rx, ry, w, label, fn, inset)
    local b = addButton({ rx = rx, ry = ry, w = w, h = 20, fn = fn })
    b.fill = inset and COL.ink or COL.panel
    b.edge = mkSquare(rx, ry, w, 20, COL.edge, 53)
    b.sq = mkSquare(rx + 1, ry + 1, w - 2, 18, b.fill, 54)
    notch(rx, ry, w, 20, inset and COL.panel or COL.ink, 54)
    b.tx = mkText(rx + math.floor((w - #label * CHAR_W) / 2), ry + 3, label, COL.dim)
    return b
end

local function centerText(b, s)
    setText(b.tx, s)
    setPos(b.tx, b.rx + math.floor((b.w - #s * CHAR_W) / 2), b.ry + 3)
end

local function stylePill(b, active, activeCol)
    local hov = UI.hover == b
    if active then
        setColor(b.edge, activeCol)
        setColor(b.sq, activeCol)
        setColor(b.tx, COL.onAccent)
    else
        setColor(b.edge, hov and COL.pinkDim or COL.edge)
        setColor(b.sq, hov and COL.rowSel or b.fill)
        setColor(b.tx, hov and COL.pinkSoft or COL.text)
    end
end

local function say(text, mood)
    UI.sayText = tostring(text)
    UI.sayMood = mood
    UI.sayUntil = now() + 2.6
    if mood == "good" then UI.happyUntil = now() + 0.45 end
    S.uiDirty = true
end
Lib.say = say

local function closePop()
    local w = UI.pop
    if not w then return end
    UI.pop = nil
    w.refresh()
    S.uiDirty = true
end

local function closeKeyPop()
    local P = UI.KP
    if not UI.kpop or not P then return end
    UI.kpop = nil
    UI.hide.kpop = true
    for i = 1, #P.rows do P.rows[i].on = false end
    UI.moved = true
    S.uiDirty = true
end

local function closePicker()
    local P = UI.P
    if not UI.picker or not P then return end
    if UI.focus == P.hexW then UI.focus = nil end
    UI.picker = nil
    UI.hide.picker = true
    for i = 1, #P.buttons do P.buttons[i].on = false end
    UI.moved = true
    S.uiDirty = true
end

local function blurAll()
    local f = UI.focus
    if f then
        UI.focus = nil
        fire(f.cb, f.value)
    end
    UI.listen = nil
    UI.confirm = nil
    UI.slide = nil
    closePop()
    closePicker()
    closeKeyPop()
    S.uiDirty = true
end

local function keyModeText(w)
    return w.mode == "hold" and "hold" or "toggle"
end

local function setKeyMode(w, mode, quiet)
    mode = mode == "hold" and "hold" or "toggle"
    if w.mode == mode then return end
    w.mode = mode
    if w.master then
        w.on = mode ~= "hold"
        fire(w.onFlip, w.on, true)
    end
    S.uiDirty = true
    if not quiet then say(w.listName .. ": " .. mode, nil) end
end

local function keySer(w)
    return tostring(w.value) .. (w.mode == "hold" and ":hold" or "")
end

local function keyDe(w, str)
    local v = tonumber(string.match(tostring(str), "^(%d+)"))
    if not v then return end
    setKeyMode(w, string.find(str, ":hold", 1, true) and "hold" or "toggle", true)
    w.set(v, true)
end

local function openKeyPop(w, b)
    local P = UI.KP
    if not P then return end
    blurAll()
    UI.kpop = w
    UI.kpx = math.max(4, b.rx + b.w - 72)
    UI.kpy = b.ry + 20
    UI.hide.kpop = false
    for i = 1, #P.rows do P.rows[i].on = true end
    UI.moved = true
    S.uiDirty = true
end

local function buildKeyPop()
    BUILD.tab = nil
    BUILD.grp = "kpop"
    local P = { rows = {} }
    UI.KP = P
    UI.hide.kpop = true
    mkSquare(0, 0, 72, 42, COL.rim, 75)
    mkSquare(1, 1, 70, 40, COL.panel, 76)
    for i, mode in ipairs({ "toggle", "hold" }) do
        local ry = 3 + (i - 1) * 18
        local r = addButton({ rx = 1, ry = ry, w = 70, h = 18, kp = true, on = false, tip = mode == "hold" and "on only while the key is held" or "each press flips it" })
        r.mode = mode
        r.sq = mkSquare(2, ry, 68, 17, COL.rowSel, 77)
        r.bead = mkCircle(12, ry + 8, 2, COL.off, 78)
        r.heart = mkMark(12, ry + 6, 2.2, COL.pink, 78)
        r.tx = mkText(22, ry + 2, mode, COL.text, { z = 79 })
        r.fn = function()
            local w = UI.kpop
            if w then setKeyMode(w, mode) end
            closeKeyPop()
        end
        P.rows[i] = r
    end
    BUILD.grp = nil
    UI.paintKeyPop = function()
        local w = UI.kpop
        if not w then return end
        for i = 1, #P.rows do
            local r = P.rows[i]
            local sel = keyModeText(w) == r.mode
            local hov = UI.hover == r
            setShow(r.sq, hov or sel)
            setColor(r.sq, sel and COL.rowSel or COL.rowHover)
            setShow(r.bead, not sel)
            setHeart(r.heart, sel)
            setColor(r.tx, sel and COL.pinkSoft or (hov and COL.bright or COL.text))
        end
    end
end

local function hsv2rgb(h, s, v)
    local h6 = h * 6
    local i = math.floor(h6) % 6
    local f = h6 - math.floor(h6)
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    local r, g, b
    if i == 0 then r, g, b = v, t, p
    elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t
    elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v
    else r, g, b = v, p, q end
    return math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5)
end

local function rgb2hsv(r, g, b)
    r, g, b = r / 255, g / 255, b / 255
    local mx, mn = math.max(r, g, b), math.min(r, g, b)
    local d = mx - mn
    local h = 0
    if d > 0 then
        if mx == r then h = ((g - b) / d) % 6
        elseif mx == g then h = (b - r) / d + 2
        else h = (r - g) / d + 4 end
        h = h / 6
    end
    return h, mx > 0 and d / mx or 0, mx
end

local function parseHex(s)
    s = string.gsub(tostring(s), "#", "")
    if #s ~= 6 or string.find(s, "[^%x]") then return nil end
    return tonumber(string.sub(s, 1, 2), 16), tonumber(string.sub(s, 3, 4), 16), tonumber(string.sub(s, 5, 6), 16)
end

local function parseColor(spec)
    if type(spec) == "table" and tonumber(spec[1]) and tonumber(spec[2]) and tonumber(spec[3]) then
        return spec[1], spec[2], spec[3]
    end
    if type(spec) == "string" then
        for i = 1, #PASTEL do
            if PASTEL[i][1] == spec then return PASTEL[i][2], PASTEL[i][3], PASTEL[i][4] end
        end
        local r, g, b = parseHex(spec)
        if r then return r, g, b end
    end
    return PASTEL[1][2], PASTEL[1][3], PASTEL[1][4]
end

local function newColor(o)
    local c = { kind = "color", name = o.name, flag = o.flag, cb = o.callback, h = 0, s = 0, v = 1 }
    local function commit(quiet)
        c.value = C(c.r, c.g, c.b)
        c.hex = string.format("%02X%02X%02X", c.r, c.g, c.b)
        if c.flag then S.flags[c.flag] = c.value end
        S.uiDirty = true
        if not quiet then fire(c.cb, c.value, "#" .. c.hex) end
    end
    c.setRGB = function(r, g, b, quiet)
        r = math.clamp(math.floor(r + 0.5), 0, 255)
        g = math.clamp(math.floor(g + 0.5), 0, 255)
        b = math.clamp(math.floor(b + 0.5), 0, 255)
        c.r, c.g, c.b = r, g, b
        local h, s, v = rgb2hsv(r, g, b)
        if s > 0 and v > 0 then c.h = h end
        c.s, c.v = s, v
        commit(quiet)
    end
    c.setHSV = function(h, s, v, quiet)
        c.h, c.s, c.v = h, s, v
        c.r, c.g, c.b = hsv2rgb(h, s, v)
        commit(quiet)
    end
    c.setHex = function(s, quiet)
        local r, g, b = parseHex(s)
        if not r then return false end
        c.setRGB(r, g, b, quiet)
        return true
    end
    c.set = function(spec, quiet)
        local r, g, b = parseColor(spec)
        c.setRGB(r, g, b, quiet)
    end
    c.refresh = function()
        local b = c.btn
        if not b then return end
        setColor(b.sq, c.value)
        setColor(b.edge, UI.picker == c and COL.pink or (UI.hover == b and COL.bright or COL.off))
    end
    c.ser = function() return c.hex end
    c.de = function(s) c.setHex(s) end
    local r, g, b = parseColor(o.default)
    c.setRGB(r, g, b, true)
    return c
end

local PK = { W = 164, H = 146, nx = 24, ny = 18, cell = 5, sw = 119, sh = 89 }

local function openPicker(c, b)
    local P = UI.P
    if not P then return end
    blurAll()
    UI.picker = c
    local ox = b.rx + b.w - PK.W
    if ox < 4 then ox = 4 end
    local oy = b.ry + b.h + 4
    if oy + PK.H > WIN_H - 2 and b.ry - PK.H - 4 > -20 then oy = b.ry - PK.H - 4 end
    UI.pox, UI.poy = ox, oy
    UI.hide.picker = false
    for i = 1, #P.buttons do P.buttons[i].on = true end
    P.gridHue = nil
    UI.moved = true
    S.uiDirty = true
end

local function mkSwatch(c, sx, sy, tip)
    local b = addButton({ rx = sx, ry = sy, w = 18, h = 12, swatch = true, tip = tip, color = c })
    b.edge = mkSquare(sx, sy, 18, 12, COL.off, 54)
    b.sq = mkSquare(sx + 1, sy + 1, 16, 10, c.value, 55)
    b.fn = function()
        if UI.picker == c then closePicker() else openPicker(c, b) end
    end
    c.btn = b
    return b
end

local function buildPicker()
    BUILD.tab = nil
    BUILD.grp = "picker"
    local P = { buttons = {}, presets = {}, cells = {} }
    UI.P = P
    UI.hide.picker = true
    local white, black = C(255, 255, 255), C(0, 0, 0)
    local function pb(b)
        b.pick = true
        b.on = false
        P.buttons[#P.buttons + 1] = b
        return addButton(b)
    end
    mkSquare(0, 0, PK.W, PK.H, COL.rim, 80)
    mkSquare(1, 1, PK.W - 2, PK.H - 2, COL.panel, 81)

    local function fade(it, a)
        it.alpha = a
        it.d.Transparency = a
    end
    P.base = mkSquare(8, 8, 120, 90, white, 82)
    for i = 0, 119 do
        fade(mkSquare(8 + i, 8, 1, 90, white, 83), 1 - i / 119)
    end
    for j = 0, 89 do
        fade(mkSquare(8, 8 + j, 120, 1, black, 84), j / 89)
    end
    P.cur = { mkSquare(0, 0, 7, 7, black, 86), mkSquare(0, 0, 5, 5, white, 87), mkSquare(0, 0, 3, 3, black, 88) }
    P.svDrag = { fromMouse = function(lx, ly)
        local c = UI.picker
        if not c then return end
        local s = math.clamp((lx - UI.pox - 8) / PK.sw, 0, 1)
        local v = 1 - math.clamp((ly - UI.poy - 8) / PK.sh, 0, 1)
        c.setHSV(c.h, s, v)
    end }
    pb({ rx = 8, ry = 8, w = 120, h = 90, fn = function() UI.slide = P.svDrag end })

    for i = 1, math.min(#PASTEL, 8) do
        local by = 8 + (i - 1) * 11
        local p = PASTEL[i]
        local b = pb({ rx = 136, ry = by, w = 20, h = 11, tip = p[1] })
        b.edge = mkSquare(136, by, 20, 9, COL.edge, 82)
        b.sq = mkSquare(137, by + 1, 18, 7, C(p[2], p[3], p[4]), 83)
        b.fn = function()
            local c = UI.picker
            if c then c.setRGB(p[2], p[3], p[4]) end
        end
        P.presets[i] = b
    end

    for k = 0, 119 do
        local r, g, b = hsv2rgb(k / 120, 1, 1)
        mkSquare(8 + k, 104, 1, 10, C(r, g, b), 82)
    end
    P.hueCur = { mkSquare(0, 102, 4, 14, black, 83), mkSquare(0, 103, 2, 12, white, 84) }
    P.hueDrag = { fromMouse = function(lx)
        local c = UI.picker
        if not c then return end
        local h = math.clamp((lx - UI.pox - 8) / PK.sw, 0, 0.999)
        local s, v = c.s, c.v
        if s < 0.02 then s = 1 end
        if v < 0.02 then v = 1 end
        c.setHSV(h, s, v)
    end }
    pb({ rx = 8, ry = 100, w = 120, h = 18, fn = function() UI.slide = P.hueDrag end })

    P.prevEdge = mkSquare(136, 120, 20, 18, COL.edge, 82)
    P.prev = mkSquare(137, 121, 18, 16, black, 83)

    local hb = pb({ rx = 8, ry = 120, w = 120, h = 18, tip = "type a hex code!" })
    hb.edge = mkSquare(8, 120, 120, 18, COL.edge, 82)
    hb.sq = mkSquare(9, 121, 118, 16, COL.ink, 83)
    hb.tx = mkText(15, 122, "", COL.text, { z = 86 })
    P.hexBtn = hb
    P.hexW = { value = "", max = 6, btn = hb }
    P.hexW.filter = function(ch) return string.find(ch, "^%x$") ~= nil end
    P.hexW.changed = function(v)
        local c = UI.picker
        if c and #v == 6 and c.setHex(v) then
            UI.focus = nil
            S.uiDirty = true
        end
    end
    hb.fn = function()
        P.hexW.value = ""
        UI.focus = P.hexW
        S.uiDirty = true
    end
    pb({ rx = 0, ry = 0, w = PK.W, h = PK.H, fn = function() end })
    BUILD.grp = nil

    UI.paintPicker = function()
        local c = UI.picker
        if not c then return end
        local t = now()
        if P.gridHue ~= c.h then
            P.gridHue = c.h
            local r, g, b = hsv2rgb(c.h, 1, 1)
            setColor(P.base, C(r, g, b))
        end
        local cx = 8 + math.floor(c.s * PK.sw + 0.5)
        local cy = 8 + math.floor((1 - c.v) * PK.sh + 0.5)
        setPos(P.cur[1], cx - 3, cy - 3)
        setPos(P.cur[2], cx - 2, cy - 2)
        setPos(P.cur[3], cx - 1, cy - 1)
        setColor(P.cur[3], c.value)
        local hx = 8 + math.floor(c.h * PK.sw + 0.5)
        setPos(P.hueCur[1], hx - 2, 102)
        setPos(P.hueCur[2], hx - 1, 103)
        setColor(P.prev, c.value)
        for i = 1, #P.presets do
            local b = P.presets[i]
            setColor(b.edge, UI.hover == b and COL.bright or COL.edge)
        end
        local focus = UI.focus == P.hexW
        setText(hb.tx, focus and ("#" .. string.upper(P.hexW.value) .. "_") or ("#" .. c.hex))
        setColor(hb.tx, focus and COL.bright or COL.text)
        setColor(hb.edge, focus and COL.pink or (UI.hover == hb and COL.pinkDim or COL.edge))
    end
end

local CAT_X, CAT_Y, CELL = 16, -30, 3
local EYES = { { CAT_X + 9, CAT_Y + 15 }, { CAT_X + 30, CAT_Y + 15 } }
local EYE = { cx = 3, cy = 3, rx = 1.5, ry = 1.5, reach = 1.5 }

local SPRITE_KEY = {
    h = "catBody", d = "hairDark", l = "hairLight", s = "skin", t = "skinDark",
    b = "bow", c = "bowDark", k = "cheek", m = "mouth", e = "lash", v = "vein", w = "shine", g = "cloth", o = "hairLine", n = "skinLine", i = "catEye", j = "irisDark", p = "catPupil",
}
local SPRITES = {
    girl = {
        scale = 1, key = SPRITE_KEY, pal = { a = C(98, 63, 76), b = C(14, 15, 16), c = C(17, 15, 18), d = C(77, 52, 69), e = C(22, 20, 22), f = C(137, 72, 84), g = C(161, 143, 141), h = C(156, 83, 87), i = C(161, 101, 96), j = C(51, 50, 64), k = C(233, 152, 133), l = C(231, 200, 185), m = C(243, 230, 212), n = C(249, 222, 191), o = C(230, 176, 162), p = C(249, 228, 197) },
        rows = {
            "................................................................................................",
            "................................................................................................",
            "................................................................................................",
            ".............................................cbbbbbba...........................................",
            ".....................................dedad..eeefffefaded........................................",
            "....................................gbccccfgceefffffcbccc.......................................",
            "...................................cchffdjeccddfifffhhhhhe......................................",
            "..................................effffffjjjjjafffiihhhiiij.....................................",
            ".................................dfffiifaafhdjjiiiiiiiiiiiia....................................",
            "................................cfiiiiiiifhhdiiaiiiiiiiiiiikgg..................................",
            "................................chiiiiiiihhhdhifhiiiiiiiiiiiil..................................",
            "...............................lchiiiiiiihhhafiiahiiiiiiiiiiidd.................................",
            "..............................lehikiiikiiiiiafiiiiiiiiiiiiiiiil.................................",
            "..............................mfkkiiikkkiiiiifiiiiiiiiiiiiiiiiec................................",
            "..............................fhhiiiiihiiiiiafiiiiihkiiiiiihihaac...............................",
            "..............................aiihiiihiiiiiiakfiiiiiiiiiihiifhaac...............................",
            ".............................aiiihiiiiiiiiiifnkahhhhhiiiifihfhaaac..............................",
            ".............................biiifiiiiiiihhinnkahhhhfaiiiahhfhaahc..............................",
            ".............................biiifiiaiiihheonnnkehaaeccfiiahfhaahc..............................",
            "............................cfiiifiifiiaihiknnnnkcaaaccccfaafhaahc..............................",
            "............................cfiihfhhfiiahffeeednnkccdbcccchaahffffj.............................",
            "............................cfiihfahfiiafeannnnnnnnkejkkkkeiahffhfj.............................",
            "............................cfhaffahfiiaaennnnnppppppkkkkcacfhffhfj.............................",
            "............................cfhaffahaiidkkkpppnppppppnnccccceaffffe.............................",
            "............................cfhafaahaiijkkbbbckknnpppnbccglcafafffj.............................",
            "............................cffadkahfiijkecbbblkpppppnbbbglecahhefd.............................",
            "............................cfaadkfhaiijcjebbclnppppnplbbgmkbahhjfd.............................",
            "............................cffadkfhaihdclljjgmnpppppplaalmkbahhaad.............................",
            "............................cfadkkahfihdkkggglmnnpppppnnnnlkbahhafd.............................",
            "............................bffekcahfihdkoononnnnpppknnnnnlkbahhafd.............................",
            "...........................dfffdcdahhhhdkoonnlnnnnppknnnnllkcjhhffd.............................",
            "...........................dffddcdahhhidkklolnnpppppnnnnnnnkcjdddfd.............................",
            ".........................ljjaaaaedahhhidknnnnpppppppppnnnnnecjdddfd.............................",
            ".........................cjjjaffedahhhidinnpppppppppnpnppplccddddfag............................",
            ".........................ejgjfhfjdahhhidknnppppppppplonpppkcdddddfafg...........................",
            "........................emmcdhhfjdahhhidbbnppppppkkkkppppeccdfddddeajg..........................",
            ".......................cbmmcfhhfddfhhhfdccdappppppppppppdcbcdfeedddcfea.........................",
            ".......................ccdefhhfadcfhhhhdccbckppppppppppicbbbcfeedemchfea........................",
            "........................gdffhhaadcfahhhdccckkkkppppppnkccbbdcfeahhgbehhgg.......................",
            ".......................acmmfhhjajcfahhhhcckkkkiclbjjocbbbbbdcdeehhfmbhhdj.......................",
            ".......................dl.ehhffadcfahhhiccekkkkhkbbccbbbbbbdcddjjfhgiedda.......................",
            "......................hdleehhffedcfahhhhcckkkkkkkkcbbbbbbbbdcjddjjfhf.leag......................",
            ".......................dlechaffcdcfahhhhhckkkkkkkkcbbbbbbbbdedddjjh.a...ccj.....................",
            ".......................dlfffjffedcfhehfhhckkkkkkkkcbbbbbbbccfjddfee.al.....c....................",
            ".......................deffddfededjhehhhhffnnkkkkkcbbbbbbbccffdeffe.jff....g....................",
            ".......................afffddecdcddfedhehffdnnkkkkkeccbbbbbdahcaffjc.eag...bi...................",
            ".......................cffeedccbcddhhddehfalnnnkkkkkccbbcecdaaahjdjjelaja.......................",
            "......................effccckkkkkichhidbaaalnnnnnkkkkkkeeecdaahhhejae.effa......................",
            "......................dfcccannokkkchhhhhedffennnpkkkkkkeeecdcahhhheae..jddg.....................",
            "......................dfcennnnnkkkchhhhhhjffcnnnpnkkkkkeedbdbahhhhjcfgcadcl.....................",
            ".....................eidcnnnpppnkkchhhihffcfjnnkppokkknebdbdbaffhhhcfdca.dje....................",
            "....................gijjcnnnpppnkkchhhihfjecifnkkknnknnebdddbadahifiadca...g....................",
            "...................aaidjknnppppkkkahhhhiffjcifnplknnppnkedddcaaahhfhddca...g....................",
            "..................iffdjccpppppkkkdhhhhhifjddcfnpnnnnpppnicddcaaaaiidddcf..dc....................",
            ".................jcffdcchhiikiikidhhhhhifjddcfppppnnnnpiicddcjaaaffaaeca.ajj....................",
            ".................jcfddckmmmmmmldddhhhffddjddbnppppnnnnpiicdddeaaaaaaddcfjcl.....................",
            ".................jcaddbkmmmmmmhddhdhdijddjddbpppppnnnnnnhaaddeeaaaacjdaace......................",
            ".................jbacdbkmmmmmmeddijhdijffjjadkppppppppnhhldddddjjfacjafjj.......................",
            ".................jcacdbklllmmmeddijfaijfhjjadknppppppniimaddddjjjjccjjada.......................",
            ".................gc.cdckhohiijeddijaaijfijeenhippppplhhimmoddfjjjjccjbdfg.......................",
            "................jcc.jjcbkilllkcdddddhfifffalmmhhhhhhhhhmmmocdddfjjcdjbjjig......................",
            "................fffffcbbklllllcddddddffhffiifmmmhiiilllmmlocddddfjcdjccjjej.....................",
            "...............ihhcfbbbbkllllllcddddddffffffffmmmmmmlllmmlocddddddccjcccjjj.....................",
        },
    },
    girlSleep = {
        scale = 1, key = SPRITE_KEY, pal = { a = C(16, 15, 18), b = C(17, 16, 18), c = C(69, 52, 70), d = C(130, 72, 83), e = C(38, 38, 48), f = C(231, 177, 163), g = C(237, 204, 184), h = C(153, 81, 87), i = C(103, 57, 73), j = C(160, 117, 113), k = C(233, 152, 133), l = C(250, 226, 194), m = C(242, 229, 212), n = C(245, 230, 210) },
        rows = {
            "................................",
            "................................",
            "..............baaaaa............",
            ".........gacafaeddddcbb.........",
            "........bbhdeeacdddhhhhb........",
            ".......jddhiiheehhhhhhjji.......",
            "......bdhhhhhhchhhhjhhhjjj......",
            "......bhhjhhhhidhdhjjjhhjhc.....",
            ".....ghjjjjjjjidhhdjjjjhjjj.....",
            ".....hhjjjjjjjidhjjhjjjjhjhb....",
            ".....jjhjjjjhhikdjjhhhhjjdhi....",
            "....ahhhjjjhhhglihhhchhhhhhib...",
            "....ahhdjijhhelllbiibbhhidhha...",
            "...adhhhhhjihbelllbbkbbdidhhdc..",
            "...adhhdhhhddlllllllllllllhhdc..",
            "...adiddhihllllllllllllllldddb..",
            "...adidihihllllllllllllllldhdc..",
            "...ahicihdhlllllllllllllllhhdc..",
            "...ahhkkhdhlaaaalllllaaaalihhc..",
            "...ahhkkhdhckgggllllklggkbihhc..",
            "...ddibchhhckggllllllllgkbchdc..",
            "..cciibchhhcklglllllllllkbccdc..",
            "..beddechhhcllllllllglllacccdi..",
            ".b.bhdechhhcalllllkfkllbaccccbe.",
            "a..bhdcdhhhcbbllllllllaaacdbccdb",
        },
    },
    vein = { scale = 2, key = SPRITE_KEY, rows = { ".v.v.", "vv.vv", ".....", "vv.vv", ".v.v." } },
    uwu = { scale = 1, key = SPRITE_KEY, rows = { "m..mm..m", "m..mm..m", ".mm..mm." } },
    pout = { scale = 1, key = SPRITE_KEY, rows = { ".mm.", "m..m" } },
    smile = { scale = 1, key = SPRITE_KEY, rows = { "m..m", ".mm." } },
}

local function buildWatermark()
    BUILD.tab = nil
    BUILD.grp = "wm"
    local t1, t2 = CFG.title[1], CFG.title[2]
    local W = { frames = 0, at = now(), calls = S.fastCalls or 0 }
    local game = tostring(CFG.game or "")
    local fa = stepped(0, 0, 10, 22, COL.rim, 30)
    local fb = stepped(1, 1, 8, 20, COL.ink, 31)
    local x = 10
    local function bar()
        mkSquare(x + 7, 5, 1, 12, COL.edge, 33)
        x = x + 15
    end
    mkMark(x + 4, 8, 2.6, COL.pink, 33)
    x = x + 14
    mkText(x, 4, t1, COL.bright, { z = 34 })
    x = x + #t1 * CHAR_W
    mkText(x, 4, t2, COL.pink, { z = 34 })
    x = x + #t2 * CHAR_W
    if game ~= "" then
        bar()
        mkText(x, 4, game, COL.text, { z = 34 })
        x = x + #game * CHAR_W
    end
    bar()
    W.fps = mkText(x, 4, "   0 fps", COL.text, { z = 34 })
    x = x + 8 * CHAR_W
    bar()
    mkText(x, 4, T.face, COL.pinkDim, { z = 34 })
    x = x + #T.face * CHAR_W + 10
    W.w = x
    setStepped(fa, x, 22)
    setStepped(fb, x - 2, 20)
    W.sparks = { mkSparkle(-5, -3, 2, COL.pinkSoft), mkSparkle(x + 4, 21, 2, COL.lav), mkSparkle(x - 12, -5, 1, COL.mint) }
    BUILD.grp = nil
    UI.wm = W
end

local SLEEP = {
    cat = {
        body = { { 1, 0, 1, 1 }, { 4, 0, 1, 1 }, { 1, 1, 4, 1 }, { 7, 1, 4, 1 }, { 0, 2, 12, 2 }, { 12, 3, 1, 1 }, { 13, 2, 1, 1 } },
        bits = { { 4, 1, 1, 2, "cheek" }, { 13, 1, 1, 2, "cheek" }, { 3, 7, 3, 1, "catEye" }, { 10, 7, 3, 1, "catEye" }, { 7, 9, 2, 1, "nose" } },
    },
    fox = {
        px = true,
        body = { { 8, 4, 22, 1 }, { 6, 5, 26, 7 }, { 1, 3, 10, 2 }, { 0, 5, 12, 7 }, { 1, -1, 3, 4 }, { 2, -3, 1, 2 }, { 7, -1, 3, 4 }, { 8, -3, 1, 2 }, { -3, 8, 3, 3 }, { 28, 2, 10, 10 }, { 30, 0, 6, 2 } },
        bits = { { 0, 9, 9, 3, "muzzle" }, { -3, 9, 3, 2, "muzzle" }, { 31, 0, 4, 3, "muzzle" }, { 2, -3, 1, 2, "catEye" }, { 8, -3, 1, 2, "catEye" }, { 2, 0, 1, 2, "cheek" }, { 8, 0, 1, 2, "cheek" }, { 3, 7, 3, 1, "catEye" }, { 8, 7, 3, 1, "catEye" }, { -3, 8, 1, 1, "catEye" }, { 28, 4, 1, 8, "rim" } },
    },
    bunny = {
        body = { { 1, -2, 1, 3 }, { 3, -2, 1, 3 }, { 1, 1, 4, 1 }, { 7, 1, 4, 1 }, { 0, 2, 12, 2 }, { 12, 2, 1, 1 } },
        bits = { { 4, -5, 1, 7, "cheek" }, { 10, -5, 1, 7, "cheek" }, { 3, 7, 3, 1, "catEye" }, { 10, 7, 3, 1, "catEye" }, { 7, 9, 2, 1, "nose" } },
    },
    bear = {
        body = { { 0, 0, 2, 1 }, { 4, 0, 2, 1 }, { 0, 1, 6, 1 }, { 7, 1, 4, 1 }, { 0, 2, 12, 2 }, { 12, 3, 1, 1 } },
        bits = { { 5, 8, 8, 4, "muzzle" }, { 2, 1, 2, 2, "muzzle" }, { 14, 1, 2, 2, "muzzle" }, { 3, 6, 3, 1, "catEye" }, { 11, 6, 3, 1, "catEye" }, { 8, 8, 2, 2, "nose" } },
    },
    panda = {
        px = true,
        body = { { 11, 0, 20, 2 }, { 8, 2, 26, 10 }, { 2, 1, 9, 2 }, { 0, 3, 13, 9 }, { 0, -1, 4, 3 }, { 8, -1, 4, 3 }, { 34, 7, 2, 3 } },
        bits = { { 0, -1, 4, 3, "patch" }, { 8, -1, 4, 3, "patch" }, { 14, 2, 6, 10, "patch" }, { 27, 8, 7, 4, "patch" }, { 2, 5, 4, 4, "patch" }, { 8, 5, 4, 4, "patch" }, { 3, 7, 2, 1, "catEye" }, { 9, 7, 2, 1, "catEye" }, { 6, 9, 2, 1, "nose" }, { 6, 10, 1, 1, "nose" } },
    },
    frog = {
        px = true,
        body = { { 6, 2, 22, 2 }, { 2, 4, 30, 8 }, { 3, -1, 6, 4 }, { 12, -1, 6, 4 }, { 24, 5, 11, 7 }, { -1, 10, 4, 2 } },
        bits = { { 8, 9, 16, 3, "muzzle" }, { 4, 1, 4, 1, "catEye" }, { 13, 1, 4, 1, "catEye" }, { 2, 7, 15, 1, "rim" }, { 17, 6, 1, 1, "rim" }, { 3, 5, 2, 1, "cheek" }, { 25, 6, 1, 5, "rim" }, { 28, 11, 6, 1, "rim" } },
    },
    penguin = {
        px = true,
        body = { { 8, 1, 22, 2 }, { 4, 3, 30, 9 }, { 2, 0, 7, 2 }, { 0, 2, 11, 10 }, { 34, 5, 3, 3 }, { -4, 7, 4, 2 }, { 33, 10, 4, 2 } },
        bits = { { 1, 4, 8, 5, "muzzle" }, { 4, 9, 29, 3, "muzzle" }, { 3, 6, 3, 1, "catEye" }, { -4, 7, 4, 2, "nose" }, { 33, 10, 4, 2, "nose" }, { 14, 6, 11, 1, "rim" }, { 24, 7, 1, 1, "rim" } },
    },
    chick = {
        body = { { 4, -1, 1, 1 }, { 3, 0, 4, 1 }, { 2, 1, 6, 1 }, { 1, 2, 8, 2 }, { 9, 2, 1, 1 } },
        bits = { { 6, 5, 3, 1, "catEye" }, { 0, 7, 3, 2, "nose" }, { 7, 8, 2, 1, "cheek" }, { 14, 8, 7, 1, "rim" } },
    },
    girl = { sprite = "girlSleep", ox = -14, oy = -25, body = {}, bits = {} },
}

local function buildKeylist()
    BUILD.tab = nil
    BUILD.grp = "kb"
    local K = { slots = {}, binds = {}, at = 0 }
    local longest = 8
    for i = 1, #UI.binds do
        local w = UI.binds[i]
        if w.listed then
            K.binds[#K.binds + 1] = w
            longest = math.max(longest, #w.listName + 9)
        end
    end
    local W = 34 + longest * CHAR_W
    K.w = W
    K.fa = stepped(0, 0, W, 40, COL.rim, 30)
    K.fb = stepped(1, 1, W - 2, 38, COL.ink, 31)
    mkText(10, 4, "keybinds", COL.pink, { z = 34 })
    mkSquare(8, 20, W - 16, 1, COL.edge, 32)

    local hx, hy, c = W - 50, -12, 3
    local art = SLEEP[T.mascot] or SLEEP.cat
    if art.px then c = 1 end
    if art.sprite then mkSprite(SPRITES[art.sprite], hx + art.ox, art.oy, 27, 28) end
    for _, r in ipairs(art.body) do
        mkSquare(hx + r[1] * c - 1, hy + r[2] * c - 1, r[3] * c + 2, r[4] * c + 2, COL.rim, 27)
    end
    for _, r in ipairs(art.body) do
        mkSquare(hx + r[1] * c, hy + r[2] * c, r[3] * c, r[4] * c, COL.catBody, 28)
    end
    for _, r in ipairs(art.bits) do
        local key = r[5]
        local color, z
        if key == "muzzle" then
            color, z = COL.muzzle or COL.cheek, 29
        elseif key == "patch" then
            color, z = COL.patch or COL.catBody, 29
        elseif key == "nose" then
            color, z = COL.nose or COL.pink, 32
        else
            color, z = COL[key] or COL.pink, 32
        end
        mkSquare(hx + r[1], hy + r[2], r[3], r[4], color, z)
    end
    K.zs = {
        mkText(hx + 17, hy - 13, "z", COL.pink, { z = 34 }),
        mkText(hx + 25, hy - 22, "z", COL.pinkSoft, { z = 34 }),
        mkText(hx + 34, hy - 32, "Z", COL.pink, { z = 34 }),
    }

    K.none = mkText(10, 25, "nothing bound..", COL.dim, { z = 34 })
    for i = 1, #K.binds do
        local y = 25 + (i - 1) * 16
        local slot = {}
        slot.bead = mkCircle(14, y + 7, 2, COL.off, 33)
        slot.heart = mkMark(14, y + 5, 2.2, COL.pink, 33)
        slot.name = mkText(24, y, "", COL.dim, { z = 34 })
        slot.key = mkText(24, y, "", COL.text, { z = 34 })
        slot.y = y
        K.slots[i] = slot
    end
    BUILD.grp = nil
    UI.kb = K
end

local function buildAnimalHead(m, hx, hy, c)
    local body
    if m == "bunny" then
        body = { { 2, -4, 2, 8 }, { 11, -4, 2, 8 }, { 1, 3, 13, 1 }, { 0, 4, 15, 6 } }
    elseif m == "bear" or m == "panda" then
        body = { { 1, 0, 2, 1 }, { 0, 1, 4, 3 }, { 12, 0, 2, 1 }, { 11, 1, 4, 3 }, { 1, 3, 13, 1 }, { 0, 4, 15, 6 } }
    elseif m == "penguin" then
        body = { { 2, 2, 11, 1 }, { 1, 3, 13, 1 }, { 0, 4, 15, 6 } }
    elseif m == "chick" then
        body = { { 7, 0, 1, 2 }, { 2, 2, 11, 1 }, { 1, 3, 13, 1 }, { 0, 4, 15, 6 } }
    elseif m == "frog" then
        body = { { 2, 1, 4, 3 }, { 9, 1, 4, 3 }, { 1, 3, 13, 1 }, { 0, 4, 15, 6 } }
        EYES[1][2] = CAT_Y + 5
        EYES[2][2] = CAT_Y + 5
    else
        body = {
            { 1, 0, 1, 1 }, { 1, 1, 2, 1 }, { 1, 2, 3, 1 },
            { 13, 0, 1, 1 }, { 12, 1, 2, 1 }, { 11, 2, 3, 1 },
            { 1, 3, 13, 1 }, { 0, 4, 15, 6 },
        }
    end
    for _, r in ipairs(body) do
        mkSquare(hx + r[1] * c - 1, hy + r[2] * c - 1, r[3] * c + 2, r[4] * c + 2, COL.rim, 44)
    end
    for _, r in ipairs(body) do
        mkSquare(hx + r[1] * c, hy + r[2] * c, r[3] * c, r[4] * c, COL.catBody, 46)
    end
    if m == "bunny" then
        mkSquare(hx + 8, hy - 9, 2, 15, COL.cheek, 47)
        mkSquare(hx + 35, hy - 9, 2, 15, COL.cheek, 47)
    elseif m == "bear" then
        mkSquare(hx + 3, hy + 4, 6, 5, COL.muzzle, 47)
        mkSquare(hx + 36, hy + 4, 6, 5, COL.muzzle, 47)
    elseif m == "panda" then
        mkSquare(hx, hy + 3, 12, 6, COL.patch, 47)
        mkSquare(hx + 3, hy, 6, 3, COL.patch, 47)
        mkSquare(hx + 33, hy + 3, 12, 6, COL.patch, 47)
        mkSquare(hx + 36, hy, 6, 3, COL.patch, 47)
    elseif m == "penguin" then
        mkSquare(hx + 6, hy + 14, 33, 16, COL.muzzle, 47)
    elseif m == "cat" or m == "fox" then
        mkSquare(hx + 2 * c, hy + 2 * c - 2, c, c + 2, COL.cheek, 47)
        mkSquare(hx + 12 * c, hy + 2 * c - 2, c, c + 2, COL.cheek, 47)
    end

    UI.eyes, UI.pupils, UI.lids = {}, {}, {}
    for i = 1, 2 do
        local ex, ey = EYES[i][1], EYES[i][2]
        if m == "panda" then mkSquare(ex - 2, ey - 2, 10, 10, COL.patch, 54) end
        UI.eyes[i] = mkSquare(ex, ey, 6, 6, COL.catEye, 55)
        UI.pupils[i] = mkSquare(ex + 2, ey + 2, 3, 3, COL.catPupil, 56)
        UI.lids[i] = mkSquare(ex, ey + 3, 6, 2, COL.catEye, 56)
        UI.lids[i].show = false
    end
    UI.brows = {
        mkTri(EYES[1][1] - 1, EYES[1][2] - 1, EYES[1][1] + 7, EYES[1][2] - 1, EYES[1][1] + 7, EYES[1][2] + 4, COL.patch or COL.catBody, 57),
        mkTri(EYES[2][1] - 1, EYES[2][2] - 1, EYES[2][1] + 7, EYES[2][2] - 1, EYES[2][1] - 1, EYES[2][2] + 4, COL.patch or COL.catBody, 57),
    }
    UI.brows[1].show = false
    UI.brows[2].show = false
    local fy = hy + 7 * c
    if m == "fox" then mkSquare(hx + 12, fy - 2, 21, 11, COL.muzzle, 47) end
    if m == "bear" then
        mkSquare(hx + 16, fy - 3, 13, 1, COL.muzzle, 47)
        mkSquare(hx + 14, fy - 2, 17, 9, COL.muzzle, 47)
        mkSquare(hx + 16, fy + 7, 13, 1, COL.muzzle, 47)
    end
    mkSquare(hx + 3, fy + 2, 5, 2, COL.cheek, 55)
    mkSquare(hx + 37, fy + 2, 5, 2, COL.cheek, 55)
    if m == "frog" then
        mkSquare(hx + 14, fy + 2, 17, 1, COL.rim, 55)
        mkSquare(hx + 13, fy + 1, 1, 1, COL.rim, 55)
        mkSquare(hx + 31, fy + 1, 1, 1, COL.rim, 55)
    elseif m == "bear" then
        mkSquare(hx + 20, fy - 1, 5, 3, COL.nose, 55)
        mkSquare(hx + 21, fy + 2, 3, 1, COL.nose, 55)
        mkSquare(hx + 22, fy + 3, 1, 2, COL.nose, 55)
        mkSquare(hx + 20, fy + 5, 2, 1, COL.nose, 55)
        mkSquare(hx + 23, fy + 5, 2, 1, COL.nose, 55)
    elseif m == "penguin" or m == "chick" then
        mkSquare(hx + 20, fy, 5, 2, COL.nose, 55)
        mkSquare(hx + 21, fy + 2, 3, 1, COL.nose, 55)
    else
        mkSquare(hx + 21, fy, 3, 2, COL.nose or COL.pink, 55)
        mkSquare(hx + 22, fy + 2, 1, 1, COL.rim, 55)
        mkSquare(hx + 19, fy + 3, 3, 1, COL.rim, 55)
        mkSquare(hx + 23, fy + 3, 3, 1, COL.rim, 55)
    end
    if m == "cat" or m == "bunny" then
        mkSquare(hx - 7, fy, 5, 1, COL.cheek, 55)
        mkSquare(hx - 6, fy + 3, 4, 1, COL.cheek, 55)
        mkSquare(hx + 47, fy, 5, 1, COL.cheek, 55)
        mkSquare(hx + 47, fy + 3, 4, 1, COL.cheek, 55)
    end
end

local function faceBits(list, ...)
    local when = {}
    for _, mood in ipairs({ ... }) do when[mood] = true end
    for i = 1, #list do
        local it = list[i]
        it.when = when
        it.show = when.open == true
        UI.face[#UI.face + 1] = it
    end
end

local function buildGirlHead(hx, hy)
    local sp = SPRITES.girl
    local ox, oy = hx - 15, hy - 33
    mkSprite(sp, ox, oy, nil, 46)
    EYES[1][1], EYES[1][2] = ox + 44, oy + 25
    EYES[2][1], EYES[2][2] = ox + 56, oy + 25
    EYE.cx, EYE.cy, EYE.rx, EYE.ry, EYE.reach = 0, 0, 0, 0, 0
    UI.eyes, UI.pupils, UI.lids, UI.brows = {}, {}, {}, {}
    for i = 1, 2 do
        local ex, ey = EYES[i][1], EYES[i][2]
        local near = i == 2
        UI.eyes[i] = mkSquare(ex, ey, 1, 1, COL.catEye, 54)
        UI.pupils[i] = mkSquare(ex, ey, 1, 1, COL.catPupil, 55)
        faceBits({ mkSquare(ex - 3, near and ey - 3 or ey - 2, 7, near and 6 or 5, sp.pal.p, 57) }, "shut")
        UI.lids[i] = mkSquare(ex - 2, ey, 5, 1, COL.catPupil, 58)
        UI.lids[i].show = false
        UI.brows[i] = mkSquare(near and ex - 3 or ex - 1, ey - 4, 4, 1, COL.catPupil, 59)
        UI.brows[i].show = false
        faceBits({ mkSquare(near and ex + 1 or ex - 5, ey - 5, 4, 1, COL.catPupil, 59) }, "mad")
    end
    faceBits(mkSprite(SPRITES.vein, ox + 28, oy + 2, nil, 58), "mad")
end

local function buildCat()
    BUILD.grp = "cat"
    local hx, hy, c = CAT_X, CAT_Y, CELL
    local m = T.mascot
    EYES[1][1], EYES[1][2] = CAT_X + 9, CAT_Y + 15
    EYES[2][1], EYES[2][2] = CAT_X + 30, CAT_Y + 15
    EYE.cx, EYE.cy, EYE.rx, EYE.ry, EYE.reach = 3, 3, 1.5, 1.5, 1.5
    UI.face = {}
    if m == "girl" then
        buildGirlHead(hx, hy)
    else
        buildAnimalHead(m, hx, hy, c)
    end

    for _, px in ipairs(m == "girl" and {} or { hx + 5, hx + 29 }) do
        mkSquare(px, -3, 11, 8, COL.rim, 59)
        mkSquare(px + 1, -2, 9, 6, COL.paw or COL.catBody, 60)
        mkSquare(px + 3, 1, 1, 3, COL.rim, 61)
        mkSquare(px + 7, 1, 1, 3, COL.rim, 61)
    end

    local bx, by = hx + (m == "girl" and 76 or 62), -29
    local my = by + 9
    mkSquare(bx - 4, my, 6, 4, COL.rim, 51)
    mkSquare(bx - 6, my + 1, 2, 3, COL.rim, 51)
    UI.bub = { x = bx, y = by }
    UI.bub.parts = {
        { mkSquare(bx + 1, by, 98, 20, COL.rim, 51), -2, 0 },
        { mkSquare(bx, by + 1, 100, 18, COL.rim, 51), 0, -2 },
        { mkSquare(bx + 2, by + 1, 96, 18, COL.panel, 52), -4, -2 },
        { mkSquare(bx + 1, by + 2, 98, 16, COL.panel, 52), -2, -4 },
    }
    mkSquare(bx - 3, my + 1, 5, 2, COL.panel, 53)
    mkSquare(bx - 5, my + 2, 2, 1, COL.panel, 53)
    UI.bub.tx = mkText(bx + 9, by + 3, "", COL.text)
    BUILD.grp = nil
end

local Tab = {}
Tab.__index = Tab
local Page = {}
Page.__index = Page
local Section = {}
Section.__index = Section

local function buildWindow()
    BUILD.tab = nil
    buildCat()
    buildPicker()
    buildKeyPop()
    buildWatermark()
    UI.frameA = stepped(0, 0, WIN_W, WIN_H, COL.rim, 48)
    UI.frameB = stepped(1, 1, WIN_W - 2, WIN_H - 2, COL.ink, 50)

    local t1, t2 = CFG.title[1], CFG.title[2]
    local n = #t1 + #t2
    local mode = LAY.tabs
    local tx = math.floor((WIN_W - (14 + n * CHAR_W)) / 2) - 2
    if mode == "header" then tx = PAD + 2 end
    mkMark(tx + 4, 17, 3.2, COL.pink, 55)
    mkText(tx + 16, 14, t1, COL.bright)
    mkText(tx + 16 + #t1 * CHAR_W, 14, t2, COL.pink)
    UI.hideTx = mkText(WIN_W - 12, 14, "", COL.dim)

    BUILD.grp = "sparkles"
    local ex = tx + 16 + n * CHAR_W
    local s1x, s2x = ex + 9, ex + 21
    if mode == "pager" then s1x, s2x = tx - 12, tx - 24 end
    UI.sparkles = {
        mkSparkle(s1x, 20, 3, COL.pinkSoft),
        mkSparkle(s2x, 13, 2, COL.lav),
        mkSparkle(WIN_W - 22, -12, 3, COL.lav),
        mkSparkle(WIN_W - 38, -22, 2, COL.pinkSoft),
        mkSparkle(8, -34, 2, COL.mint),
    }
    BUILD.grp = nil
    UI.tabX = mode == "header" and (ex + 34) or PAD

    if mode == "side" then
        UI.sideBox = panelBox(PAD, BODY_Y, LAY.side, 40)
    elseif mode == "pager" then
        local function step(d)
            local cnt = #UI.tabs
            if cnt == 0 then return end
            local idx = 1
            for i = 1, cnt do
                if UI.tabs[i] == UI.tab then idx = i end
            end
            UI.tabs[(idx - 1 + d) % cnt + 1].pick()
        end
        local prev = pill(PAD, TAB_Y, 24, "<", function() step(-1) end)
        local nxt = pill(WIN_W - PAD - 24, TAB_Y, 24, ">", function() step(1) end)
        local mid = pill(PAD + 28, TAB_Y, WIN_W - PAD * 2 - 56, "", function() step(1) end)
        UI.paintPager = function()
            local idx = 1
            for i = 1, #UI.tabs do
                if UI.tabs[i] == UI.tab then idx = i end
            end
            stylePill(prev, false)
            stylePill(nxt, false)
            stylePill(mid, true, COL.pink)
            centerText(mid, (UI.tab and UI.tab.name or "") .. "  " .. idx .. "/" .. #UI.tabs)
        end
    end
end

function Lib.tab(name)
    BUILD.tab = nil
    local t = setmetatable({ name = name, pages = {} }, Tab)
    local mode = LAY.tabs
    local function pick()
        if UI.tab ~= t then
            blurAll()
            UI.tab = t
        end
    end
    t.pick = pick
    if mode == "side" then
        local rx, ry, w = PAD + 4, BODY_Y + 6 + #UI.tabs * 24, LAY.side - 8
        local b = addButton({ rx = rx, ry = ry, w = w, h = 22, fn = pick })
        b.sq = mkSquare(rx, ry, w, 21, COL.rowHover, 53)
        b.bead = mkCircle(rx + 11, ry + 10, 2, COL.off, 55)
        b.heart = mkMark(rx + 11, ry + 8, 2.4, COL.pink, 55)
        b.tx = mkText(rx + 22, ry + 4, fit(name, w - 26), COL.text)
        t.btn = b
        t.paint = function(active)
            local hov = UI.hover == b
            setShow(b.sq, active or hov)
            setColor(b.sq, active and COL.rowSel or COL.rowHover)
            setShow(b.bead, not active)
            setHeart(b.heart, active)
            setColor(b.tx, active and COL.pinkSoft or (hov and COL.bright or COL.text))
        end
    elseif mode == "pager" then
        t.btn = { fn = pick }
        t.paint = function() end
    else
        local w = #name * CHAR_W + 22
        t.btn = pill(UI.tabX, TAB_Y, w, name, pick)
        t.paint = function(active) stylePill(t.btn, active, COL.pink) end
        UI.tabX = UI.tabX + w + 4
    end
    UI.tabs[#UI.tabs + 1] = t
    if not UI.tab then UI.tab = t end
    return t
end

function Tab:page(name)
    local p = setmetatable({ name = name, owner = self, colY = {} }, Page)
    for i = 1, COLS do p.colY[i] = BODY_Y end
    self.pages[#self.pages + 1] = p
    if not self.cur then self.cur = p end
    if not name then return p end
    local tab = self
    p.pick = function()
        if tab.cur ~= p then
            blurAll()
            tab.cur = p
            say(name .. " ~", nil)
        end
    end
    return p
end

function Tab:buildPageRow(y)
    local named = {}
    for i = 1, #self.pages do
        if self.pages[i].name then named[#named + 1] = self.pages[i] end
    end
    if #named == 0 then return end
    BUILD.tab = self
    local gap = 12
    local total = -gap
    for i = 1, #named do
        named[i].ew = #named[i].name * CHAR_W + 26
        total = total + named[i].ew + gap
    end
    local x0 = math.floor((WIN_W - total) / 2)
    for i = 1, #named do
        local p = named[i]
        local b = addButton({ rx = x0, ry = y, w = p.ew, h = 17, fn = p.pick })
        mkSquare(x0, y + 8, p.ew, 1, COL.ink, 52)
        local bead = mkCircle(x0 + 10, y + 8, 2, COL.off, 55)
        local heart = mkMark(x0 + 10, y + 6, 2.2, COL.pink, 55)
        local tx = mkText(x0 + 19, y + 1, p.name, COL.dim)
        p.btn = b
        p.paint = function(active)
            local hov = UI.hover == b
            setShow(bead, not active)
            setHeart(heart, active)
            setColor(bead, hov and COL.pinkDim or COL.off)
            setColor(tx, active and COL.pink or (hov and COL.bright or COL.dim))
        end
        x0 = x0 + p.ew + gap
    end
end

function Tab:paintPages()
    for i = 1, #self.pages do
        local p = self.pages[i]
        if p.paint then p.paint(self.cur == p) end
    end
end

function Tab:section(title, side)
    if #self.pages == 0 then self:page(nil) end
    return self.pages[1]:section(title, side)
end

function Page:section(title, side)
    BUILD.tab = self
    local ci = 1
    if COLS == 2 then
        ci = side == "right" and 2 or 1
    elseif COLS > 2 then
        for i = 2, COLS do
            if self.colY[i] < self.colY[ci] then ci = i end
        end
    end
    local x = BODY_X + (ci - 1) * (COL_W + GAP)
    local y = self.colY[ci]
    local sec = setmetatable({ tab = self, ci = ci, x = x, y = y, cy = y + 12 }, Section)
    sec.box = panelBox(x, y, COL_W, 20)
    local label = fit(title, COL_W - 60)
    local lw = #label * CHAR_W
    local sx = x + math.floor((COL_W - (lw + 26)) / 2)
    mkSquare(sx, y, lw + 26, 1, COL.ink, 54)
    mkSparkle(sx + 6, y, 2, COL.pinkSoft)
    mkText(sx + 13, y - 7, label, COL.pink)
    mkSparkle(sx + 19 + lw, y, 2, COL.pinkSoft)
    self.colY[ci] = y + 20 + GAP + 6
    return sec
end

function Section:_add(w, h)
    self.cy = self.cy + h
    local total = self.cy - self.y + 6
    setBoxH(self.box, total)
    self.tab.colY[self.ci] = self.y + total + GAP + 6
    w.tab = self.tab
    w.flag = w.flag or w.name
    UI.widgets[#UI.widgets + 1] = w
    if w.kind ~= "button" and w.kind ~= "label" then S.flags[w.flag] = w.value end
    w.get = function() return w.value end
    return w
end

local function bracketKey(right, y, tip)
    local b = addButton({ rx = right - 30, ry = y, w = 30, h = 20, tip = tip })
    b.tx = mkText(right - 21, y + 3, "[-]", COL.dim)
    b.paint = function(vk, listening)
        local str = listening and "[...]" or ("[" .. (vk ~= 0 and keyName(vk) or "-") .. "]")
        setRight(b.tx, right, str)
        b.rx = right - #str * CHAR_W - 4
        b.w = #str * CHAR_W + 8
        setColor(b.tx, listening and COL.lav or (UI.hover == b and COL.pinkSoft or (vk ~= 0 and COL.pink or COL.dim)))
    end
    return b
end

local function listenFor(w)
    return function()
        if UI.listen == w then
            UI.listen = nil
        else
            UI.listen = w
            UI.listenHeld = {}
            for i = 1, #VKLIST do
                if iskeypressed(VKLIST[i]) == true then UI.listenHeld[VKLIST[i]] = true end
            end
        end
        S.uiDirty = true
    end
end

function Section:toggle(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local w = { kind = "toggle", name = o.name, flag = o.flag, value = o.default == true, cb = o.callback }
    local trim = 0
    if o.color then
        local co = type(o.color) == "table" and o.color or { default = o.color }
        local c = newColor({ name = o.name .. " colour", flag = co.flag or ((o.flag or o.name) .. "_color"), default = co.default, callback = co.callback })
        mkSwatch(c, T.toggle == "switch" and (x + COL_W - 62) or (x + COL_W - 28), y + 4, co.tip or "pick a colour!")
        c.tab = self.tab
        c.get = function() return c.value end
        UI.widgets[#UI.widgets + 1] = c
        w.color = c
        trim = 24
    end
    if o.key then
        local ko = type(o.key) == "table" and o.key or { default = o.key }
        local kw = { kind = "keybind", name = o.name .. " key", flag = ko.flag or ((o.flag or o.name) .. "_key"), value = ko.default or 0, cb = ko.callback, prev = true }
        kw.master = w
        kw.on = true
        kw.listed = ko.list ~= false
        kw.listName = o.name
        kw.active = function() return w.value == true and kw.on == true end
        kw.onFlip = function(on, quiet)
            fire(w.cb, w.value, kw.active())
            if not quiet then say(o.name .. (on and " on <3" or " paused"), on and "good" or nil) end
        end
        local right = x + COL_W - 10
        if T.toggle == "switch" then right = x + COL_W - 44 end
        if w.color then right = right - 24 end
        local kb = bracketKey(right, y, ko.tip or "click: set key, right click: mode")
        kb.fn = listenFor(kw)
        kw.btn = kb
        kw.set = function(vk, quiet)
            vk = tonumber(vk) or 0
            kw.value = vk
            kw.prev = true
            S.flags[kw.flag] = vk
            S.uiDirty = true
            fire(kw.cb, vk)
            if not quiet then say(o.name .. " = " .. keyName(vk), nil) end
        end
        kw.refresh = function() kb.paint(kw.value, UI.listen == kw) end
        kw.ser = function() return keySer(kw) end
        kw.de = function(str) keyDe(kw, str) end
        kb.keyw = kw
        kw.get = function() return kw.value end
        kw.tab = self.tab
        S.flags[kw.flag] = kw.value
        UI.binds[#UI.binds + 1] = kw
        UI.widgets[#UI.widgets + 1] = kw
        w.key = kw
        trim = trim + 52
    end
    w.active = function()
        return w.value == true and (w.key == nil or w.key.on == true)
    end
    local b = addButton({ rx = x + 4, ry = y, w = COL_W - 8, h = 20, tip = o.tip })
    b.sq = mkSquare(x + 4, y, COL_W - 8, 19, COL.rowHover, 53)
    local paint
    if T.toggle == "switch" then
        local sx, sy = x + COL_W - 38, y + 4
        local tr = { mkSquare(sx + 1, sy, 24, 12, COL.off, 54), mkSquare(sx, sy + 1, 26, 10, COL.off, 54) }
        local knob = mkCircle(sx + 6, sy + 6, 4, COL.dim, 55)
        b.tx = mkText(x + 10, y + 3, fit(o.name, COL_W - 56 - trim), COL.text)
        paint = function(on, hov)
            local c = on and COL.pink or (hov and COL.pinkDim or COL.off)
            setColor(tr[1], c)
            setColor(tr[2], c)
            setPos(knob, on and sx + 20 or sx + 6, sy + 6)
            setColor(knob, on and COL.onAccent or COL.dim)
        end
    elseif T.toggle == "check" then
        local bx, by = x + 10, y + 4
        local edge = mkSquare(bx, by, 12, 12, COL.off, 54)
        mkSquare(bx + 1, by + 1, 10, 10, COL.ink, 55)
        local fill = mkSquare(bx + 3, by + 3, 6, 6, COL.pink, 56)
        b.tx = mkText(x + 28, y + 3, fit(o.name, COL_W - 40 - trim), COL.text)
        paint = function(on, hov)
            setColor(edge, on and COL.pink or (hov and COL.pinkDim or COL.off))
            setShow(fill, on)
        end
    else
        local bead = mkCircle(x + 16, y + 9, 3, COL.off, 55)
        local heart = mkMark(x + 16, y + 7, 2.6, COL.pink, 55)
        b.tx = mkText(x + 28, y + 3, fit(o.name, COL_W - 40 - trim), COL.text)
        paint = function(on, hov)
            setShow(bead, not on)
            setHeart(heart, on)
            setColor(bead, hov and COL.pinkDim or COL.off)
        end
    end
    w.set = function(v, quiet)
        v = v == true
        if v == w.value then return end
        w.value = v
        if v and w.key then w.key.on = w.key.mode ~= "hold" end
        S.flags[w.flag] = v
        S.uiDirty = true
        fire(w.cb, v, w.active())
        if not quiet then say(o.name .. (v and " on <3" or " off"), v and "good" or nil) end
    end
    b.fn = function() w.set(not w.value) end
    w.refresh = function()
        local hov = UI.hover == b
        setShow(b.sq, hov)
        paint(w.value, hov)
        setColor(b.tx, w.value and COL.pinkSoft or (hov and COL.bright or COL.text))
    end
    w.ser = function() return w.value and "1" or "0" end
    w.de = function(s) w.set(s == "1", true) end
    return self:_add(w, o.h or 20)
end

function Section:slider(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local lo, hi = o.min or 0, o.max or 100
    local step = o.step or 1
    local dec = o.decimals
    if not dec then
        dec = 0
        local s = step
        while dec < 4 and math.abs(s - math.floor(s + 0.5)) > 1e-6 do
            s = s * 10
            dec = dec + 1
        end
    end
    local fmt = "%." .. dec .. "f"
    local suffix = o.suffix or ""
    local tw = COL_W - 21
    local tx0 = x + 11
    local function snap(v)
        v = math.clamp(tonumber(v) or lo, lo, hi)
        v = lo + math.floor((v - lo) / step + 0.5) * step
        local m = 10 ^ dec
        v = math.floor(v * m + 0.5) / m
        return math.clamp(v, lo, hi)
    end
    local w = { kind = "slider", name = o.name, flag = o.flag, value = snap(o.default or lo), cb = o.callback }
    local b = addButton({ rx = x + 6, ry = y + 14, w = COL_W - 12, h = 20, tip = o.tip })
    b.slide = w
    b.fn = function() UI.slide = w end
    w.label = mkText(x + 10, y + 2, o.name, COL.text)
    w.val = mkText(tx0, y + 2, "", COL.pinkSoft)
    w.track = mkSquare(tx0, y + 22, tw, 4, COL.off, 53)
    w.fillSq = mkSquare(tx0, y + 22, 1, 4, COL.pink, 54)
    w.knob = mkCircle(tx0, y + 24, 5, COL.pink, 55)
    w.dot = mkCircle(tx0, y + 24, 2, COL.bright, 56)
    w.text = function() return string.format(fmt, w.value) .. suffix end
    w.set = function(v, quiet)
        v = snap(v)
        if math.abs(v - w.value) < 1e-9 then return end
        w.value = v
        S.flags[w.flag] = v
        S.uiDirty = true
        fire(w.cb, v)
        if not quiet then say(o.name .. " " .. w.text(), nil) end
    end
    w.fromMouse = function(lx)
        local p = math.clamp((lx - tx0 - 3) / (tw - 6), 0, 1)
        w.set(lo + p * (hi - lo))
    end
    w.refresh = function()
        local hov = UI.hover == b or UI.slide == w
        local p = hi > lo and (w.value - lo) / (hi - lo) or 0
        local fw = 3 + math.floor((tw - 6) * p + 0.5)
        setSize(w.fillSq, math.max(1, fw), 4)
        setShow(w.fillSq, fw >= 1)
        setPos(w.knob, tx0 + fw, y + 24)
        setPos(w.dot, tx0 + fw, y + 24)
        setColor(w.dot, UI.slide == w and COL.onAccent or (COL.dot or COL.bright))
        setColor(w.knob, hov and COL.pinkSoft or COL.pink)
        local vt = w.text()
        setRight(w.val, tx0 + tw, vt)
        setText(w.label, fit(o.name, tw - (#vt + 1) * CHAR_W))
        setColor(w.label, hov and COL.bright or COL.text)
    end
    w.ser = function() return tostring(w.value) end
    w.de = function(s) local v = tonumber(s) if v then w.set(v, true) end end
    return self:_add(w, 36)
end

function Section:dropdown(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local bw = COL_W - 20
    if o.half then
        bw = math.floor((bw - 4) / 2)
        if o.half == "right" then x = x + bw + 4 end
    end
    local opts = o.options or {}
    local w = { kind = "dropdown", name = o.name, flag = o.flag, cb = o.callback, multi = o.multi == true, options = opts }
    if w.multi then
        w.value = {}
        if type(o.default) == "table" then
            for _, name in ipairs(o.default) do w.value[name] = true end
        end
    else
        w.value = o.default or opts[1]
    end
    local top = o.compact and 2 or 20
    if not o.compact then mkText(x + 10, y + 2, fit(o.name, bw), COL.text) end
    local b = addButton({ rx = x + 10, ry = y + top, w = bw, h = 20, tip = o.tip })
    b.edge = mkSquare(x + 10, y + top, bw, 20, COL.edge, 53)
    b.sq = mkSquare(x + 11, y + top + 1, bw - 2, 18, COL.ink, 54)
    notch(x + 10, y + top, bw, 20, COL.panel, 54)
    b.tx = mkText(x + 18, y + top + 3, "", COL.pinkSoft)
    local ax, ay = x + 10 + bw - 14, y + top + 7
    b.arrow = {}
    for i = 1, 5 do b.arrow[i] = mkSquare(ax + i - 1, ay, 1, 2, COL.dim, 58) end
    w.btn = b

    local py = y + top + 21
    local ph = #opts * 18 + 4
    local parts = {
        mkSquare(x + 10, py, bw, ph, COL.rim, 70),
        mkSquare(x + 11, py + 1, bw - 2, ph - 2, COL.panel, 71),
    }
    parts[1].show = false
    parts[2].show = false
    w.rows = {}
    local function picked(name)
        if w.multi then return w.value[name] == true end
        return w.value == name
    end
    local function summary()
        if not w.multi then return tostring(w.value or "-") end
        local t = {}
        for _, name in ipairs(opts) do
            if w.value[name] then t[#t + 1] = name end
        end
        if #t == 0 then return "none" end
        return table.concat(t, ", ")
    end
    w.set = function(v, quiet)
        if w.multi then
            local nv = {}
            if type(v) == "table" then
                for k, val in pairs(v) do
                    if type(k) == "number" then nv[val] = true elseif val then nv[k] = true end
                end
            end
            w.value = nv
        else
            if v == w.value then return end
            local known = false
            for _, name in ipairs(opts) do
                if name == v then known = true end
            end
            if not known then return end
            w.value = v
        end
        S.flags[w.flag] = w.value
        S.uiDirty = true
        fire(w.cb, w.value)
        if not quiet then say(o.name .. ": " .. summary(), nil) end
    end
    for i, name in ipairs(opts) do
        local ry = py + 2 + (i - 1) * 18
        local r = addButton({ rx = x + 11, ry = ry, w = bw - 2, h = 18, pop = true, on = false })
        r.sq = mkSquare(x + 12, ry, bw - 4, 17, COL.rowSel, 72)
        r.bead = mkCircle(x + 22, ry + 8, 2, COL.off, 73)
        r.heart = mkMark(x + 22, ry + 6, 2.2, COL.pink, 73)
        r.tx = mkText(x + 32, ry + 2, fit(name, bw - 30), COL.text, { z = 74 })
        r.sq.show = false
        r.bead.show = false
        r.tx.show = false
        setHeart(r.heart, false)
        r.fn = function()
            if w.multi then
                local nv = {}
                for k, val in pairs(w.value) do nv[k] = val end
                nv[name] = not nv[name] or nil
                w.set(nv)
            else
                w.set(name)
                closePop()
            end
        end
        w.rows[i] = r
    end
    w.popBottom = py + ph
    w.popUpTop = y + top - 1 - ph
    w.flip = function()
        local dy = -(ph + 22)
        local function shift(it)
            if it.tri then
                it.tri[2], it.tri[4], it.tri[6] = it.tri[2] + dy, it.tri[4] + dy, it.tri[6] + dy
            else
                it.ry = it.ry + dy
            end
            it.placed = false
        end
        shift(parts[1])
        shift(parts[2])
        for i = 1, #w.rows do
            local r = w.rows[i]
            r.ry = r.ry + dy
            shift(r.sq)
            shift(r.bead)
            shift(r.tx)
            for k = 1, #r.heart do shift(r.heart[k]) end
        end
    end
    b.fn = function()
        if UI.pop == w then
            closePop()
        else
            closePop()
            UI.pop = w
            for i = 1, #w.rows do w.rows[i].on = true end
            S.uiDirty = true
        end
    end
    w.refresh = function()
        local open = UI.pop == w
        local hov = UI.hover == b
        setColor(b.edge, open and COL.pink or (hov and COL.pinkDim or COL.edge))
        for i = 1, 5 do
            local step = 2 - math.abs(i - 3)
            setColor(b.arrow[i], open and COL.pink or COL.dim)
            setPos(b.arrow[i], ax + i - 1, ay + (open and (2 - step) or step) * 2)
        end
        setText(b.tx, fit(((o.compact and not o.half) and (o.name .. ": ") or "") .. summary(), bw - (o.half and 22 or 30)))
        setShow(parts[1], open)
        setShow(parts[2], open)
        for i = 1, #w.rows do
            local r = w.rows[i]
            local sel = picked(opts[i])
            local rh = UI.hover == r
            r.on = open
            setShow(r.sq, open and (rh or sel))
            setColor(r.sq, sel and COL.rowSel or COL.rowHover)
            setShow(r.bead, open and not sel)
            setHeart(r.heart, open and sel)
            setShow(r.tx, open)
            setColor(r.tx, sel and COL.pinkSoft or (rh and COL.bright or COL.text))
        end
    end
    w.ser = function()
        if not w.multi then return tostring(w.value or "") end
        local t = {}
        for _, name in ipairs(opts) do
            if w.value[name] then t[#t + 1] = name end
        end
        return table.concat(t, "|")
    end
    w.de = function(s)
        if w.multi then
            local t = {}
            for name in string.gmatch(s, "[^|]+") do t[#t + 1] = name end
            w.set(t, true)
        else
            for _, name in ipairs(opts) do
                if name == s then w.set(name, true) end
            end
        end
    end
    return self:_add(w, o.half == "left" and 0 or (o.h or (o.compact and 26 or 44)))
end

function Section:keybind(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local w = { kind = "keybind", name = o.name, flag = o.flag, value = o.default or 0, cb = o.callback, onPress = o.pressed, link = o.link, prev = true }
    w.master = o.master
    w.on = o.on ~= false
    w.onFlip = o.flipped
    w.listed = o.list ~= false and (o.link ~= nil or o.pressed ~= nil or o.master ~= nil)
    w.listName = o.listName or (o.master and o.master.name) or (o.link and o.link.name) or o.name
    w.active = function()
        return w.master ~= nil and w.master.value == true and w.on == true
    end
    w.label = mkText(x + 10, y + 3, fit(o.name, COL_W - 82), COL.text)
    local b = bracketKey(x + COL_W - 10, y, o.tip)
    w.btn = b
    b.fn = listenFor(w)
    w.set = function(vk, quiet)
        vk = tonumber(vk) or 0
        w.value = vk
        w.prev = true
        S.flags[w.flag] = vk
        S.uiDirty = true
        fire(w.cb, vk)
        if not quiet then say(o.name .. " = " .. keyName(vk), nil) end
    end
    w.refresh = function()
        b.paint(w.value, UI.listen == w)
    end
    w.ser = function() return keySer(w) end
    w.de = function(str) keyDe(w, str) end
    b.keyw = w
    UI.binds[#UI.binds + 1] = w
    return self:_add(w, 20)
end

function Section:button(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local w = { kind = "button", name = o.name, cb = o.callback, flash = 0 }
    local b = pill(x + 10, y + 2, COL_W - 20, o.name, nil, true)
    b.tip = o.tip
    w.btn = b
    w.ask = o.confirm
    b.fn = function()
        if w.ask and UI.confirm ~= w then
            UI.confirm = w
            UI.confirmUntil = now() + 7
            S.uiDirty = true
            return
        end
        UI.confirm = nil
        w.flash = now() + 0.18
        UI.dirtyAt = w.flash
        S.uiDirty = true
        fire(w.cb)
    end
    w.refresh = function()
        local confirming = UI.confirm == w
        stylePill(b, confirming or now() < w.flash, confirming and COL.bad or COL.pink)
        centerText(b, confirming and "agree" or fit(o.name, COL_W - 30))
    end
    return self:_add(w, 26)
end

function Section:textbox(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local bw = COL_W - 20
    local w = { kind = "textbox", name = o.name, flag = o.flag, value = o.default or "", cb = o.callback, changed = o.changed, max = o.max or 24, hint = o.placeholder or "type here..." }
    local top = o.compact and 2 or 20
    if not o.compact then mkText(x + 10, y + 2, fit(o.name, bw), COL.text) end
    local b = addButton({ rx = x + 10, ry = y + top, w = bw, h = 20, tip = o.tip })
    b.edge = mkSquare(x + 10, y + top, bw, 20, COL.edge, 53)
    b.sq = mkSquare(x + 11, y + top + 1, bw - 2, 18, COL.ink, 54)
    notch(x + 10, y + top, bw, 20, COL.panel, 54)
    b.tx = mkText(x + 18, y + top + 3, "", COL.dim)
    w.btn = b
    b.fn = function()
        UI.focus = w
        S.uiDirty = true
    end
    w.set = function(v, quiet)
        w.value = string.sub(tostring(v or ""), 1, w.max)
        S.flags[w.flag] = w.value
        S.uiDirty = true
        fire(w.cb, w.value)
    end
    w.refresh = function()
        local focus = UI.focus == w
        local s
        if w.value == "" and not focus then
            s = w.hint
        else
            s = w.value .. (focus and "_" or "")
        end
        local n = math.floor((bw - 16) / CHAR_W)
        if focus and #s > n then s = string.sub(s, -n) else s = fit(s, bw - 16) end
        setText(b.tx, s)
        setColor(b.tx, (w.value ~= "" or focus) and COL.bright or COL.dim)
        setColor(b.edge, focus and COL.pink or (UI.hover == b and COL.pinkDim or COL.edge))
    end
    w.ser = function() return w.value end
    w.de = function(s) w.set(s, true) end
    return self:_add(w, o.compact and 26 or 44)
end

function Section:colorpicker(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local c = newColor({ name = o.name, flag = o.flag or o.name, default = o.default, callback = o.callback })
    mkSwatch(c, x + COL_W - 28, y + 4, o.tip or "pick a colour!")
    c.label = mkText(x + 10, y + 3, fit(o.name, COL_W - 48), COL.text)
    return self:_add(c, 20)
end

function Section:pills(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local opts = o.options
    local n = #opts
    local gap = 3
    local total = COL_W - 20
    local cw = math.floor((total - gap * (n - 1)) / n)
    local w = { kind = "pills", name = o.name, flag = o.flag, value = o.default or opts[1], cb = o.callback, cells = {} }
    for i = 1, n do
        local name = opts[i]
        local cx = x + 10 + (i - 1) * (cw + gap)
        local wd = i == n and (x + 10 + total - cx) or cw
        local label = o.labels and o.labels[i] or name
        local b = addButton({ rx = cx, ry = y + 2, w = wd, h = 18, tip = o.tips and o.tips[i] or o.tip })
        b.edge = mkSquare(cx, y + 2, wd, 18, COL.edge, 53)
        b.sq = mkSquare(cx + 1, y + 3, wd - 2, 16, COL.ink, 54)
        b.tx = mkText(cx + math.floor((wd - #label * CHAR_W) / 2), y + 4, label, COL.dim)
        b.color = o.colors and o.colors[i] or nil
        b.fn = function() w.set(name) end
        w.cells[i] = b
    end
    w.set = function(v, quiet)
        local known = false
        for i = 1, n do
            if opts[i] == v then known = true end
        end
        if not known or v == w.value then return end
        w.value = v
        S.flags[w.flag] = v
        S.uiDirty = true
        fire(w.cb, v)
    end
    w.refresh = function()
        for i = 1, n do
            local b = w.cells[i]
            local on = opts[i] == w.value
            local hov = UI.hover == b
            local c = b.color or COL.pink
            setColor(b.edge, on and c or (hov and COL.pinkDim or COL.edge))
            setColor(b.sq, on and c or COL.ink)
            setColor(b.tx, on and COL.onAccent or (b.color or (hov and COL.pinkSoft or COL.text)))
        end
    end
    w.ser = function() return tostring(w.value) end
    w.de = function(s) w.set(s, true) end
    return self:_add(w, 24)
end

function Section:buttons(list)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local n = #list
    local gap = 4
    local total = COL_W - 20
    local cw = math.floor((total - gap * (n - 1)) / n)
    local w = { kind = "button", name = list[1].name, parts = {} }
    for i = 1, n do
        local o = list[i]
        local cx = x + 10 + (i - 1) * (cw + gap)
        local b = pill(cx, y + 2, i == n and (x + 10 + total - cx) or cw, o.name, nil, true)
        b.tip = o.tip
        local p = { b = b, flash = 0 }
        b.fn = function()
            p.flash = now() + 0.18
            UI.dirtyAt = p.flash
            S.uiDirty = true
            fire(o.callback)
        end
        w.parts[i] = p
    end
    w.refresh = function()
        for i = 1, n do
            local p = w.parts[i]
            stylePill(p.b, now() < p.flash, COL.pink)
        end
    end
    return self:_add(w, list.h or 26)
end

function Section:list(o)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local rows = o.rows or 6
    local rh = o.rowH or 18
    local bw = COL_W - 20
    local w = { kind = "list", name = o.name or "list", flag = o.flag, items = {}, page = 1, cb = o.callback, rows = {} }
    local function pages() return math.max(1, math.ceil(#w.items / rows)) end
    for i = 1, rows do
        local ry = y + 2 + (i - 1) * rh
        local st
        if o.stars then
            st = addButton({ rx = x + COL_W - 28, ry = ry, w = 20, h = rh, tip = o.starTip })
            st.star = mkStarShape(x + COL_W - 18, ry + rh / 2, 0, COL.warn, 56)
            st.fn = function()
                local idx = (w.page - 1) * rows + i
                local it = w.items[idx]
                if not it then return end
                it.fav = not it.fav
                S.uiDirty = true
                fire(o.onStar, it, idx)
            end
        end
        local b = addButton({ rx = x + 6, ry = ry, w = COL_W - 12, h = rh, tip = o.tip })
        b.st = st
        b.sq = mkSquare(x + 6, ry, COL_W - 12, rh - 1, COL.rowHover, 53)
        b.bead = mkCircle(x + 16, ry + rh / 2 - 1, 2, COL.off, 55)
        b.heart = mkMark(x + 16, ry + rh / 2 - 3, 2.2, COL.pink, 55)
        b.tx = mkText(x + 26, ry + rh / 2 - 7, "", COL.text)
        b.fn = function()
            local idx = (w.page - 1) * rows + i
            local it = w.items[idx]
            if not it then return end
            if o.double then
                local t = now()
                local again = w.armed == idx and t - (w.armedAt or 0) < 0.45
                w.armed, w.armedAt = idx, t
                if not again then return end
                w.armed = nil
            end
            fire(w.cb, it, idx)
        end
        w.rows[i] = b
    end
    local py = y + 3 + rows * rh
    local right = x + 10 + bw
    local bare = o.pager == false
    local prev, nxt, ptx, note
    if not bare then
    prev = addButton({ rx = right - 64, ry = py, w = 16, h = 18, fn = function()
        w.page = math.max(1, w.page - 1)
        S.uiDirty = true
    end })
    prev.tx = mkText(right - 60, py + 2, "<", COL.dim)
    nxt = addButton({ rx = right - 16, ry = py, w = 16, h = 18, fn = function()
        w.page = math.min(pages(), w.page + 1)
        S.uiDirty = true
    end })
    nxt.tx = mkText(right - 12, py + 2, ">", COL.dim)
    ptx = mkText(right - 40, py + 2, "1/1", COL.dim)
    note = mkText(x + 10, py + 2, "", COL.dim)
    end
    w.setItems = function(items)
        w.items = items or {}
        w.page = math.min(w.page, pages())
        S.uiDirty = true
    end
    w.pick = function(text)
        w.picked = text
        S.uiDirty = true
    end
    w.note = function(s)
        w.noteText = s
        S.uiDirty = true
    end
    w.refresh = function()
        for i = 1, rows do
            local b = w.rows[i]
            local it = w.items[(w.page - 1) * rows + i]
            local has = it ~= nil
            local sel = has and w.picked ~= nil and it.text == w.picked
            local hov = UI.hover == b
            b.on = has
            setShow(b.sq, has and (hov or sel))
            setColor(b.sq, sel and COL.rowSel or COL.rowHover)
            setShow(b.bead, has and not sel)
            setColor(b.bead, has and it.color or COL.off)
            setHeart(b.heart, sel)
            setShow(b.tx, has)
            if b.st then
                local sh = UI.hover == b.st
                b.st.on = has
                setHeart(b.st.star, has and (it.fav == true or hov or sh), (has and it.fav) and COL.warn or (sh and COL.pinkSoft or COL.off))
                if sh then setShow(b.sq, has) end
            end
            if has then
                setText(b.tx, fit(it.text, COL_W - (b.st and 58 or 40)))
                setColor(b.tx, sel and COL.pinkSoft or (hov and COL.bright or COL.text))
            end
        end
        if bare then return end
        local s = string.format("%d/%d", w.page, pages())
        setText(ptx, s)
        setPos(ptx, right - 32 - math.floor(#s * CHAR_W / 2), py + 2)
        setColor(prev.tx, UI.hover == prev and COL.pink or COL.dim)
        setColor(nxt.tx, UI.hover == nxt and COL.pink or COL.dim)
        setText(note, fit(w.noteText or string.format("%d items", #w.items), bw - 76))
    end
    return self:_add(w, rows * rh + (bare and (o.pad or 6) or 22))
end

function Section:label(text, color)
    BUILD.tab = self.tab
    local x, y = self.x, self.cy
    local w = { kind = "label", name = text }
    w.tx = mkText(x + 10, y + 2, fit(text, COL_W - 20), color or COL.dim)
    w.set = function(s) setText(w.tx, fit(s, COL_W - 20)) end
    w.refresh = function() end
    return self:_add(w, 18)
end

local function finish()
    BUILD.tab = nil
    local bottom = BODY_Y + 36
    for i = 1, #UI.tabs do
        local t = UI.tabs[i]
        for p = 1, #t.pages do
            local pg = t.pages[p]
            for c = 1, COLS do bottom = math.max(bottom, pg.colY[c] - GAP - 6) end
        end
    end
    if UI.sideBox then
        bottom = math.max(bottom, BODY_Y + 12 + #UI.tabs * 24)
        setBoxH(UI.sideBox, bottom - BODY_Y)
    end
    local flipLimit = bottom
    for i = 1, #UI.tabs do
        local t = UI.tabs[i]
        for p = 1, #t.pages do
            if t.pages[p].name then bottom = flipLimit + 10 end
        end
    end
    for i = 1, #UI.tabs do
        UI.tabs[i]:buildPageRow(bottom)
        BUILD.tab = nil
    end
    WIN_H = bottom + 32
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        if w.flip and w.popBottom > flipLimit + 4 and w.popUpTop >= 34 then w.flip() end
    end
    setStepped(UI.frameA, WIN_W, WIN_H)
    setStepped(UI.frameB, WIN_W - 2, WIN_H - 2)
    mkSquare(PAD, bottom + 8, WIN_W - PAD * 2, 1, COL.edge, 51)
    mkText(PAD, bottom + 13, "made with <3", COL.dim)
    mkText(WIN_W - PAD - #T.face * CHAR_W, bottom + 13, T.face, COL.pinkDim)
    local cam = workspace.CurrentCamera
    local vs = cam and cam.ViewportSize
    if vs and vs.X and vs.X > WIN_W and vs.Y > WIN_H + 50 then
        UI.x = math.floor((vs.X - WIN_W) / 2)
        UI.y = math.floor((vs.Y - WIN_H) / 2) + 20
    end
    buildKeylist()
    S.uiDirty = true
end

S.cfg = { names = {}, auto = nil, sel = "default", base = {}, over = {} }

local function cfgClean(name)
    name = string.lower(tostring(name or ""))
    name = string.gsub(name, "[^%w _%-]", "")
    name = string.gsub(name, "^%s+", "")
    name = string.gsub(name, "%s+$", "")
    return string.sub(name, 1, 16)
end

local function cfgPath(name)
    return CFG.dir .. "/cfg_" .. name .. ".txt"
end

local function cfgWriteIndex()
    local t = { "auto=" .. (S.cfg.auto or "") }
    for i = 1, #S.cfg.names do t[#t + 1] = S.cfg.names[i] end
    ensureDir()
    pcall(writefile, CFG.dir .. "/configs.txt", table.concat(t, "\n"))
end

local function cfgReadIndex()
    local C = S.cfg
    C.names, C.auto = {}, nil
    local ok, txt = pcall(readfile, CFG.dir .. "/configs.txt")
    if ok and type(txt) == "string" then
        for line in string.gmatch(txt, "[^\n]+") do
            local auto = string.match(line, "^auto=(.*)$")
            if auto then
                if auto ~= "" then C.auto = auto end
            else
                C.names[#C.names + 1] = line
            end
        end
    else
        local ok2, old = pcall(readfile, CFG.dir .. "/config.txt")
        if ok2 and type(old) == "string" then
            ensureDir()
            pcall(writefile, cfgPath("my config"), old)
            C.names[1] = "my config"
            cfgWriteIndex()
        end
    end
    for i = 1, #C.names do
        if C.names[i] == "default" then
            local ok3, old = pcall(readfile, cfgPath("default"))
            if ok3 and type(old) == "string" then pcall(writefile, cfgPath("my config"), old) end
            C.names[i] = "my config"
            if C.auto == "default" then C.auto = "my config" end
            cfgWriteIndex()
        end
    end
    local kept, dropped = {}, false
    for i = 1, #C.names do
        local okf, body = pcall(readfile, cfgPath(C.names[i]))
        if okf and type(body) == "string" then kept[#kept + 1] = C.names[i] else dropped = true end
    end
    C.names = kept
    local found = false
    for i = 1, #C.names do
        if C.names[i] == C.auto then found = true end
    end
    if dropped then
        if not found then C.auto = nil end
        cfgWriteIndex()
    end
    if not found then C.auto = nil end
    C.sel = C.auto or "default"
end

local function cfgSnapshot()
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        local flag = tostring(w.flag)
        if w.ser and w.de and string.sub(flag, 1, 2) ~= "__" and flag ~= "theme" and flag ~= "menu_key" then
            S.cfg.base[flag] = w.ser()
        end
    end
end

local function cfgLoadDefault()
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        local v = w.de and S.cfg.base[w.flag]
        if v then pcall(w.de, v) end
    end
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        local v = S.cfg.over[w.flag]
        if v ~= nil and w.set then pcall(w.set, v, true) end
    end
    S.cfg.sel = "default"
    S.uiDirty = true
    return true
end

function Lib.defaults(t)
    for k, v in pairs(t or {}) do S.cfg.over[k] = v end
    return Lib
end

local CFG_MAX = 4

local function cfgHas(name)
    for i = 1, #S.cfg.names do
        if S.cfg.names[i] == name then return true end
    end
    return false
end

local function cfgDelete(name)
    if name == "default" or not cfgHas(name) then return false end
    local kept = {}
    for i = 1, #S.cfg.names do
        if S.cfg.names[i] ~= name then kept[#kept + 1] = S.cfg.names[i] end
    end
    S.cfg.names = kept
    if S.cfg.auto == name then S.cfg.auto = nil end
    if S.cfg.sel == name then S.cfg.sel = "default" end
    pcall(delfile, cfgPath(name))
    cfgWriteIndex()
    return true
end

function Lib.save(name)
    name = cfgClean(name or S.cfg.sel)
    if name == "" or name == "default" then return false end
    if not cfgHas(name) and #S.cfg.names >= CFG_MAX then return false, "max" end
    local t = {}
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        if w.ser and string.sub(tostring(w.flag), 1, 2) ~= "__" then t[#t + 1] = w.flag .. "=" .. w.ser() end
    end
    if UI.kbMoved then t[#t + 1] = "__keylist=" .. UI.kx .. "," .. UI.ky end
    ensureDir()
    local ok = pcall(writefile, cfgPath(name), table.concat(t, "\n"))
    if not ok then return false end
    local known = false
    for i = 1, #S.cfg.names do
        if S.cfg.names[i] == name then known = true end
    end
    if not known then S.cfg.names[#S.cfg.names + 1] = name end
    S.cfg.sel = name
    cfgWriteIndex()
    return true
end

function Lib.load(name)
    name = cfgClean(name or S.cfg.sel)
    if name == "default" then return cfgLoadDefault() end
    local ok, txt = pcall(readfile, cfgPath(name))
    if not ok or type(txt) ~= "string" then return false end
    local vals = {}
    for k, v in string.gmatch(txt, "([^=\n]+)=([^\n]*)") do vals[k] = v end
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        local v = w.de and string.sub(tostring(w.flag), 1, 2) ~= "__" and vals[w.flag]
        if v then pcall(w.de, v) end
    end
    local kx, ky = string.match(vals.__keylist or "", "^(%-?%d+),(%-?%d+)")
    if kx and ky then
        UI.kx, UI.ky, UI.kbMoved = tonumber(kx), tonumber(ky), true
        UI.moved = true
    end
    S.cfg.sel = name
    S.uiDirty = true
    return true
end

local function runBuilder()
    buildWindow()
    if S.builder then S.builder(Lib) end
    finish()
end

local function rebuild(themeName)
    local snap = {}
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        if w.ser and w.flag then snap[w.flag] = w.ser() end
    end
    local tabName = UI.tab and UI.tab.name
    local pageOf = {}
    for i = 1, #UI.tabs do
        local t = UI.tabs[i]
        pageOf[t.name] = t.cur and t.cur.name
    end
    local x, y = UI.x, UI.y
    for _, it in ipairs(UI.items) do pcall(function() it.d:Remove() end) end
    UI.items, UI.buttons, UI.widgets, UI.tabs, UI.binds, UI.hide = {}, {}, {}, {}, {}, {}
    UI.tab, UI.hover, UI.pop, UI.picker, UI.focus, UI.listen, UI.confirm, UI.slide = nil, nil, nil, nil, nil, nil, nil, nil
    UI.sideBox, UI.paintPager, UI.paintPicker, UI.P, UI.kb = nil, nil, nil, nil, nil
    UI.kpop, UI.KP, UI.paintKeyPop = nil, nil, nil
    for k in pairs(S.flags) do S.flags[k] = nil end
    applyTheme(themeName)
    ensureDir()
    pcall(writefile, CFG.dir .. "/theme.txt", S.theme)
    runBuilder()
    UI.x, UI.y = x, y
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        local v = w.de and w.flag ~= "theme" and snap[w.flag]
        if v then pcall(w.de, v) end
    end
    for i = 1, #UI.tabs do
        local t = UI.tabs[i]
        if t.name == tabName then UI.tab = t end
        for p = 1, #t.pages do
            if t.pages[p].name and t.pages[p].name == pageOf[t.name] then t.cur = t.pages[p] end
        end
    end
    UI.moved = true
    S.uiDirty = true
    say(S.theme .. " theme <3", "good")
end

local function refreshUI()
    S.uiDirty = false
    local t = now()
    for i = 1, #UI.tabs do
        local tab = UI.tabs[i]
        tab.paint(tab == UI.tab)
    end
    if UI.tab then UI.tab:paintPages() end
    local page = UI.tab and UI.tab.cur
    if UI.paintPager then UI.paintPager() end
    if UI.paintPicker then UI.paintPicker() end
    if UI.paintKeyPop then UI.paintKeyPop() end
    for i = 1, #UI.widgets do
        local w = UI.widgets[i]
        if w.tab == page then w.refresh() end
    end
    setRight(UI.hideTx, WIN_W - PAD, keyName(CFG.toggleKey) .. ": hide")

    local btxt, bcol = T.idle, COL.text
    if UI.confirm then
        btxt, bcol = UI.confirm.ask, COL.bad
    elseif UI.listen then
        btxt, bcol = "press a key! esc = none", COL.warn
    elseif UI.sayText and t < (UI.sayUntil or 0) then
        btxt = UI.sayText
        bcol = UI.sayMood == "bad" and COL.bad or (UI.sayMood == "good" and COL.mint or COL.text)
    elseif UI.focus then
        btxt = "type away! enter = done"
    elseif UI.hover and UI.hover.tip then
        btxt = UI.hover.tip
    end
    btxt = fit(btxt, WIN_W - 84 - 16)
    setText(UI.bub.tx, btxt)
    setColor(UI.bub.tx, bcol)
    local bw = #btxt * CHAR_W + 18
    for _, p in ipairs(UI.bub.parts) do setSize(p[1], bw + p[2], 20 + p[3]) end
end

local function animate()
    local t = now()
    if UI.confirm and t > (UI.confirmUntil or 0) then
        UI.confirm = nil
        S.uiDirty = true
    end
    if UI.sayText and t > (UI.sayUntil or 0) then
        UI.sayText = nil
        S.uiDirty = true
    end
    if UI.dirtyAt and t >= UI.dirtyAt then
        UI.dirtyAt = nil
        S.uiDirty = true
    end
    local angry = UI.confirm ~= nil
    local blink = not angry and ((t % 4.6) < 0.14 or t < (UI.happyUntil or 0))
    for i = 1, 2 do
        local ex, ey = EYES[i][1], EYES[i][2]
        setShow(UI.brows[i], angry)
        setColor(UI.eyes[i], angry and COL.bad or COL.catEye)
        setShow(UI.eyes[i], not blink)
        setShow(UI.pupils[i], not blink)
        setShow(UI.lids[i], blink)
        if not blink then
            local dx, dy = (UI.lx or ex) - (ex + EYE.cx), (UI.ly or ey) - (ey + EYE.cy)
            local len = math.sqrt(dx * dx + dy * dy)
            local k = len > 0.5 and (math.min(EYE.reach, len / 14) / len) or 0
            setPos(UI.pupils[i], ex + math.floor(EYE.rx + dx * k + 0.5), ey + math.floor(EYE.ry + dy * k + 0.5))
        end
    end
    local mood = angry and "mad" or (blink and "shut" or "open")
    for i = 1, #UI.face do
        local it = UI.face[i]
        setShow(it, it.when[mood] == true)
    end
    if UI.fading or t - (UI.sparkAt or 0) < 0.05 then return end
    UI.sparkAt = t
    for i = 1, #UI.sparkles do
        local sp = UI.sparkles[i]
        local a = 0.2 + 0.8 * (0.5 + 0.5 * math.sin(t * 2.6 + sp.phase))
        sp[1].d.Transparency = a
        sp[2].d.Transparency = a
    end
end

local function updateWatermark()
    local W = UI.wm
    if not W or UI.hide.wm then return end
    local t = now()
    if t - W.at >= 0.5 then
        local calls = S.fastCalls or 0
        local fps = math.floor((calls - W.calls) / (t - W.at) + 0.5)
        W.at, W.calls = t, calls
        setText(W.fps, string.format("%4d fps", math.max(0, math.min(9999, fps))))
        local cam = workspace.CurrentCamera
        local vs = cam and cam.ViewportSize
        if vs and vs.X and vs.X > W.w + 40 then
            local wx = math.floor(vs.X - W.w - 16)
            if wx ~= UI.wx then
                UI.wx, UI.wy = wx, 14
                UI.moved = true
            end
        end
    end
    if UI.fading or t - (W.sparkAt or 0) < 0.05 then return end
    W.sparkAt = t
    for i = 1, #W.sparks do
        local sp = W.sparks[i]
        local a = 0.2 + 0.8 * (0.5 + 0.5 * math.sin(t * 2.2 + i * 1.7))
        sp[1].d.Transparency = a
        sp[2].d.Transparency = a
    end
end

local function updateKeylist()
    local K = UI.kb
    if not K or UI.hide.kb then return end
    local t = now()
    do
        K.at = t
        local n = 0
        for i = 1, #K.binds do
            local w = K.binds[i]
            if w.value ~= 0 then
                n = n + 1
                local slot = K.slots[n]
                local active
                if w.master then
                    active = w.active()
                else
                    active = (w.link ~= nil and w.link.value == true) or (w.flashAt ~= nil and t - w.flashAt < 0.35)
                end
                local label = w.listName .. " - "
                setText(slot.name, label)
                setText(slot.key, string.upper(keyName(w.value)))
                setPos(slot.key, 24 + #label * CHAR_W, slot.y)
                setShow(slot.name, true)
                setShow(slot.key, true)
                setShow(slot.bead, not active)
                setHeart(slot.heart, active)
                setColor(slot.name, active and COL.pinkSoft or COL.dim)
                setColor(slot.key, active and COL.pink or COL.text)
            end
        end
        for i = n + 1, #K.slots do
            local slot = K.slots[i]
            setShow(slot.name, false)
            setShow(slot.key, false)
            setShow(slot.bead, false)
            setHeart(slot.heart, false)
        end
        setShow(K.none, n == 0)
        local h = 25 + math.max(1, n) * 16 + 5
        K.h = h
        setStepped(K.fa, K.w, h)
        setStepped(K.fb, K.w - 2, h - 2)
        if not UI.kbMoved and t - (K.posAt or 0) > 1 then
            K.posAt = t
            local cam = workspace.CurrentCamera
            local vs = cam and cam.ViewportSize
            if vs and vs.Y and vs.Y > 200 then
                local ky = math.floor(vs.Y * 0.42)
                if ky ~= UI.ky then
                    UI.ky = ky
                    UI.moved = true
                end
            end
        end
    end
    if UI.fading or t - (K.zAt or 0) < 0.05 then return end
    K.zAt = t
    for i = 1, #K.zs do
        local ph = (t * 0.5 - i * 0.22) % 1
        K.zs[i].d.Transparency = math.max(0, math.sin(ph * math.pi))
    end
end

local function placeUI()
    local moved = UI.moved
    UI.moved = false
    local x, y = UI.x, UI.y
    local tab, hide = UI.tab, UI.hide
    local page = tab and tab.cur
    for i = 1, #UI.items do
        local it = UI.items[i]
        local grp = it.grp
        local vis
        if grp == "wm" or grp == "kb" then
            vis = it.show and not hide[grp]
        else
            vis = UI.open and it.show and (it.tab == nil or it.tab == tab or it.tab == page) and not (grp and hide[grp])
        end
        if vis and (moved or not it.placed) then
            local d = it.d
            local ox, oy = x, y
            if grp == "wm" then
                ox, oy = UI.wx, UI.wy
            elseif grp == "kb" then
                ox, oy = UI.kx, UI.ky
            elseif grp == "kpop" then
                ox, oy = x + UI.kpx, y + UI.kpy
            elseif grp == "picker" then
                ox, oy = x + UI.pox, y + UI.poy
            end
            if it.tri then
                local p = it.tri
                d.PointA = Vector2.new(ox + p[1], oy + p[2])
                d.PointB = Vector2.new(ox + p[3], oy + p[4])
                d.PointC = Vector2.new(ox + p[5], oy + p[6])
            elseif it.line then
                local p = it.line
                d.From = Vector2.new(ox + p[1], oy + p[2])
                d.To = Vector2.new(ox + p[3], oy + p[4])
            else
                d.Position = Vector2.new(ox + it.rx, oy + it.ry)
            end
            it.placed = true
        elseif moved then
            it.placed = false
        end
        if vis ~= it.vis then
            it.vis = vis
            it.d.Visible = vis
        end
    end
end

local KEYMAP = {}
do
    local function kv(name)
        local ok, e = pcall(function() return Enum.KeyCode[name] end)
        if not ok or e == nil then return nil end
        if type(e) == "number" then return e end
        local ok2, v = pcall(function() return e.Value end)
        return ok2 and v or nil
    end
    for c = string.byte("A"), string.byte("Z") do
        local v = kv(string.char(c))
        if v then KEYMAP[v] = string.lower(string.char(c)) end
        if not KEYMAP[c] then KEYMAP[c] = string.lower(string.char(c)) end
    end
    local digits = { "Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" }
    for i, n in ipairs(digits) do
        local v = kv(n)
        if v then KEYMAP[v] = tostring(i - 1) end
    end
    local extra = { Space = " ", Quote = "'", Minus = "-", Period = "." }
    for n, ch in pairs(extra) do
        local v = kv(n)
        if v then KEYMAP[v] = ch end
    end
end

local function onKey(kc)
    local w = UI.focus
    if not UI.open or not w then return end
    local ch = KEYMAP[kc]
    if ch and #w.value < w.max then
        if w.filter and not w.filter(ch) then return end
        if iskeypressed(0x10) == true then ch = string.upper(ch) end
        w.value = w.value .. ch
        if w.flag then S.flags[w.flag] = w.value end
        S.uiDirty = true
        fire(w.changed, w.value)
    end
end

local function keyRepeat(vk, id, fn)
    UI.rep = UI.rep or {}
    local down = iskeypressed(vk) == true
    local due = UI.rep[id]
    local t = now()
    if down then
        if not due then
            UI.rep[id] = t + 0.4
            fn()
        elseif t >= due then
            UI.rep[id] = t + 0.06
            fn()
        end
    else
        UI.rep[id] = nil
    end
end

local function unfocus()
    local w = UI.focus
    if not w then return end
    UI.focus = nil
    S.uiDirty = true
    fire(w.cb, w.value)
end

local function pollKeys()
    local w = UI.focus
    if w then
        keyRepeat(0x08, "back", function()
            if #w.value > 0 then
                w.value = string.sub(w.value, 1, -2)
                if w.flag then S.flags[w.flag] = w.value end
                S.uiDirty = true
                fire(w.changed, w.value)
            end
        end)
        keyRepeat(0x0D, "enter", unfocus)
        keyRepeat(0x1B, "esc", unfocus)
    end
end

local function pollListen()
    local w = UI.listen
    if not w then return end
    for i = 1, #VKLIST do
        local vk = VKLIST[i]
        local down = iskeypressed(vk) == true
        if down and not UI.listenHeld[vk] then
            UI.listen = nil
            UI.prevToggle = true
            w.set(vk == 0x1B and 0 or vk)
            return
        end
        if not down then UI.listenHeld[vk] = nil end
    end
end

local function pollBinds(active)
    for i = 1, #UI.binds do
        local w = UI.binds[i]
        local down = w.value ~= 0 and iskeypressed(w.value) == true
        local held = down and active and not UI.focus and not UI.listen
        if w.mode == "hold" and (w.master or w.link) then
            if w.master then
                local want = held and w.master.value == true
                if w.on ~= want then
                    w.on = want
                    fire(w.onFlip, want, true)
                end
            elseif w.link.value ~= held then
                w.link.set(held, true)
            end
        elseif down and not w.prev and active and not UI.focus and not UI.listen then
            if w.master then
                if w.master.value == true then
                    w.on = not w.on
                    fire(w.onFlip, w.on)
                end
            else
                if w.link then w.link.set(not w.link.value) end
                w.flashAt = now()
                fire(w.onPress, w.value)
            end
        end
        w.down = down and active and not UI.focus and not UI.listen
        w.prev = down
    end
end

local function hit(b, lx, ly)
    if b.pick then lx, ly = lx - UI.pox, ly - UI.poy end
    if b.kp then lx, ly = lx - UI.kpx, ly - UI.kpy end
    local tb = b.tab
    return b.on and (tb == nil or tb == UI.tab or tb == (UI.tab and UI.tab.cur)) and lx >= b.rx and lx < b.rx + b.w and ly >= b.ry and ly < b.ry + b.h
end

local function pollKeysFast(active)
    local tdown = iskeypressed(CFG.toggleKey) == true
    if tdown and not UI.prevToggle and active and not UI.listen and not UI.focus then
        UI.open = not UI.open
        blurAll()
        S.uiDirty = true
    end
    UI.prevToggle = tdown
    pollBinds(active)
end

local function uiLoop()
    local mouse = nil
    local prevDown = false
    local dragging, dox, doy = false, 0, 0
    local kbDrag, kdx, kdy = false, 0, 0
    local vx, vy, vAt = 0, 0, -10
    local refreshAt = 0
    while S.running do
        local ok, err = pcall(function()
            if not mouse then
                local lp = Players.LocalPlayer
                mouse = lp and lp:GetMouse()
                if not mouse then return end
            end
            if UI.pendingTheme then
                local name = UI.pendingTheme
                UI.pendingTheme = nil
                rebuild(name)
            end
            local active = isrbxactive() == true
            if now() - (S.fastAt or 0) > 0.25 then pollKeysFast(active) end
            local mdown = ismouse1pressed() == true and now() >= (UI.synthUntil or 0)
            local hover = nil
            if UI.open and active then
                pollKeys()
                pollListen()
                local t = now()
                if t - vAt > 1 then
                    vAt = t
                    local cam = workspace.CurrentCamera
                    local vs = cam and cam.ViewportSize
                    if vs then vx, vy = vs.X, vs.Y end
                end
                local mx, my = mouse.X or 0, mouse.Y or 0
                local locked = math.abs(mx - vx / 2) < 1.5 and math.abs(my - vy / 2) < 1.5
                local lx, ly = mx - UI.x, my - UI.y
                UI.lx, UI.ly = lx, ly
                if not locked and not dragging and not UI.slide then
                    local pop = UI.pop
                    if pop then
                        for i = 1, #pop.rows do
                            if hit(pop.rows[i], lx, ly) then
                                hover = pop.rows[i]
                                break
                            end
                        end
                    end
                    if not hover then
                        for i = 1, #UI.buttons do
                            local b = UI.buttons[i]
                            if not b.pop and hit(b, lx, ly) then
                                hover = b
                                break
                            end
                        end
                    end
                end
                if mdown and not prevDown and not locked then
                    local swallow = false
                    if UI.focus and hover ~= UI.focus.btn then unfocus() end
                    if UI.listen and hover ~= UI.listen.btn then
                        UI.listen = nil
                        S.uiDirty = true
                    end
                    if UI.confirm and hover ~= UI.confirm.btn then
                        UI.confirm = nil
                        S.uiDirty = true
                    end
                    if UI.pop and not (hover and hover.pop) then
                        closePop()
                        swallow = true
                    end
                    if UI.kpop and not (hover and hover.kp) then
                        closeKeyPop()
                        swallow = true
                    end
                    if UI.picker and not (hover and hover.pick) then
                        local other = hover and hover.swatch and hover.color ~= UI.picker
                        closePicker()
                        if not other then swallow = true end
                    end
                    if hover and not swallow then
                        hover.fn()
                        if not S.running then return end
                    elseif not hover and not swallow and lx >= 0 and lx <= WIN_W and ly >= 0 and ly <= 30 then
                        dragging = true
                        dox, doy = lx, ly
                    elseif not hover and not swallow and UI.kb and not UI.hide.kb and mx >= UI.kx and mx <= UI.kx + UI.kb.w and my >= UI.ky - 14 and my <= UI.ky + (UI.kb.h or 40) then
                        kbDrag = true
                        kdx, kdy = mx - UI.kx, my - UI.ky
                    end
                end
                if UI.slide then
                    if mdown and not locked then
                        UI.slide.fromMouse(lx, ly)
                    else
                        UI.slide = nil
                        S.uiDirty = true
                    end
                end
                if kbDrag then
                    if mdown and not locked then
                        local nx, ny = mx - kdx, my - kdy
                        if nx ~= UI.kx or ny ~= UI.ky then
                            UI.kx, UI.ky = nx, ny
                            UI.kbMoved = true
                            UI.moved = true
                        end
                    else
                        kbDrag = false
                    end
                end
                if dragging then
                    if mdown and not locked then
                        local nx, ny = mx - dox, my - doy
                        if nx ~= UI.x or ny ~= UI.y then
                            UI.x, UI.y = nx, ny
                            UI.moved = true
                        end
                    else
                        dragging = false
                    end
                end
            else
                dragging = false
                kbDrag = false
                UI.slide = nil
            end
            prevDown = mdown
            local rdown = UI.open and active and iskeypressed(0x02) == true
            if rdown and not UI.prevR and hover and hover.keyw and (hover.keyw.master or hover.keyw.link) then
                openKeyPop(hover.keyw, hover)
            end
            UI.prevR = rdown
            if hover ~= UI.hover then
                UI.hover = hover
                S.uiDirty = true
            end
            if UI.open then animate() end
            updateWatermark()
            updateKeylist()
            if UI.open and (S.uiDirty or now() - refreshAt > 0.5) then
                refreshAt = now()
                refreshUI()
            end
            placeUI()
        end)
        if not ok then print("[kawaii] ui error: " .. tostring(err)) end
        task.wait(0.008)
    end
end

local function intro()
    local baseY = UI.y
    local t0 = now()
    UI.fading = true
    refreshUI()
    while S.running do
        local a = math.min(1, (now() - t0) / 0.4)
        local ease = 1 - (1 - a) ^ 2
        UI.y = baseY + math.floor((1 - ease) * 16)
        UI.moved = true
        placeUI()
        for i = 1, #UI.items do UI.items[i].d.Transparency = ease * (UI.items[i].alpha or 1) end
        if a >= 1 then break end
        task.wait(0.016)
    end
    UI.y = baseY
    UI.moved = true
    UI.fading = false
end

local function prepare()
    if S.prepared then return end
    S.prepared = true
    for _, name in ipairs({ "theme.txt", "config.txt" }) do
        local have = pcall(readfile, CFG.dir .. "/" .. name)
        if not have then
            local ok, old = pcall(readfile, "kawaii_ui/" .. name)
            if ok and type(old) == "string" then
                ensureDir()
                pcall(writefile, CFG.dir .. "/" .. name, old)
            end
        end
    end
    loadSaved()
    cfgReadIndex()
    applyTheme(THEME)
    applyLayout(LAYOUT)
end

local function dropSplash()
    local objs = S.splash
    if not objs then return end
    S.splash = nil
    for i = 1, #objs do pcall(function() objs[i]:Remove() end) end
end

function Lib.stop()
    S.running = false
    Lib.running = false
    for i = 1, #S.stopHooks do pcall(S.stopHooks[i]) end
    dropSplash()
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    for _, it in ipairs(UI.items) do pcall(function() it.d:Remove() end) end
    UI.items = {}
    UI.buttons = {}
    UI.widgets = {}
    UI.binds = {}
    if _G.KawaiiUI == Lib then _G.KawaiiUI = nil end
end

local function claim()
    if S.claimed then return end
    S.claimed = true
    if _G.KawaiiUI and _G.KawaiiUI ~= Lib and _G.KawaiiUI.stop then pcall(_G.KawaiiUI.stop) end
    _G.KawaiiUI = Lib
end

function Lib.setup(o)
    o = o or {}
    if o.title then CFG.title = o.title end
    if o.dir then CFG.root = o.dir end
    if o.game then CFG.game = tostring(o.game) end
    if not CFG.game then
        print("[kawaii] setup needs a game name, e.g. game = 'blade ball'")
        CFG.game = "unnamed"
    end
    CFG.dir = CFG.root .. "/" .. CFG.game
    if o.toggleKey then CFG.toggleKey = o.toggleKey end
    if o.intro ~= nil then CFG.intro = o.intro end
    if o.theme and THEMES[o.theme] then THEME = o.theme end
    if o.layout and LAYOUTS[o.layout] then LAYOUT = o.layout end
    claim()
    return Lib
end

function Lib.loading(o)
    o = o or {}
    claim()
    prepare()
    local steps = o.steps or {}
    local label = o.text or "loading necessities"
    local W, H = 284, 104
    local n0 = #UI.items
    BUILD.tab = nil
    buildCat()
    BUILD.grp = nil
    local bub = UI.bub
    stepped(0, 0, W, H, COL.rim, 48)
    stepped(1, 1, W - 2, H - 2, COL.ink, 50)
    local t1, t2 = CFG.title[1], CFG.title[2]
    local n = #t1 + #t2
    local tx0 = math.floor((W - (14 + n * CHAR_W)) / 2) - 2
    mkMark(tx0 + 4, 17, 3.2, COL.pink, 55)
    mkText(tx0 + 16, 14, t1, COL.bright)
    mkText(tx0 + 16 + #t1 * CHAR_W, 14, t2, COL.pink)
    local ex = tx0 + 16 + n * CHAR_W
    mkSparkle(ex + 9, 20, 3, COL.pinkSoft)
    mkSparkle(ex + 21, 13, 2, COL.lav)
    mkSparkle(W - 22, -12, 3, COL.lav)
    mkSparkle(W - 38, -22, 2, COL.pinkSoft)
    mkSparkle(8, -34, 2, COL.mint)
    local box = panelBox(PAD, 34, W - PAD * 2, 40)
    local main = mkText(math.floor((W - (#label + 2) * CHAR_W) / 2), 38, label .. "..", COL.text)
    local marks = {}
    local gap = 22
    local mx0 = math.floor(W / 2 - (#steps - 1) * gap / 2)
    for i = 1, #steps do
        local cx = mx0 + (i - 1) * gap
        local bead = mkCircle(cx, 63, 3, COL.off, 55)
        local heart = mkMark(cx, 61, 2.6, COL.pink, 55)
        setHeart(heart, false)
        marks[i] = { bead = bead, heart = heart }
    end
    mkSquare(PAD, H - 24, W - PAD * 2, 1, COL.edge, 51)
    mkText(PAD, H - 19, "made with <3", COL.dim)
    mkText(W - PAD - #T.face * CHAR_W, H - 19, T.face, COL.pinkDim)
    local items = {}
    for i = #UI.items, n0 + 1, -1 do
        items[#items + 1] = UI.items[i]
        UI.items[i] = nil
    end
    local objs = {}
    for i = 1, #items do objs[i] = items[i].d end
    S.splash = objs
    local cam = workspace.CurrentCamera
    local vs = cam and cam.ViewportSize
    local ox = math.floor(((vs and vs.X or 1280) - W) / 2)
    local oy = math.floor(((vs and vs.Y or 720) - H) / 2) + 20
    local function place()
        for i = 1, #items do
            local it = items[i]
            local d = it.d
            if it.tri then
                local p = it.tri
                d.PointA = Vector2.new(ox + p[1], oy + p[2])
                d.PointB = Vector2.new(ox + p[3], oy + p[4])
                d.PointC = Vector2.new(ox + p[5], oy + p[6])
            elseif it.line then
                local p = it.line
                d.From = Vector2.new(ox + p[1], oy + p[2])
                d.To = Vector2.new(ox + p[3], oy + p[4])
            else
                d.Position = Vector2.new(ox + it.rx, oy + it.ry)
            end
            d.Visible = it.show == true
        end
    end
    local function talk(text, color)
        local btxt = fit(text, W - 110)
        setText(bub.tx, btxt)
        setColor(bub.tx, color or COL.text)
        local bw = #btxt * CHAR_W + 18
        for _, p in ipairs(bub.parts) do setSize(p[1], bw + p[2], 20 + p[3]) end
    end
    talk(T.idle)
    place()
    task.spawn(function()
        local t0 = now()
        task.wait(0.05)
        for i = 1, #steps do
            if not S.running or S.splash ~= objs then return end
            local st = steps[i]
            talk(tostring(st[1]) .. "..", COL.warn)
            setColor(marks[i].bead, COL.pinkDim)
            place()
            task.wait(0.03)
            local ok, err = pcall(st[2])
            if not ok then print("[kawaii] loading " .. tostring(st[1]) .. ": " .. tostring(err)) end
            if S.splash ~= objs then return end
            setShow(marks[i].bead, false)
            setHeart(marks[i].heart, true)
            place()
        end
        if S.splash ~= objs then return end
        setText(main, label .. " <3")
        talk("ready! <3", COL.mint)
        place()
        while S.running and now() - t0 < 0.6 do task.wait(0.03) end
        task.wait(0.15)
        dropSplash()
        if S.running then fire(o.done) end
    end)
    return Lib
end

function Lib.build(fn)
    claim()
    if not S.built then
        S.built = true
        prepare()
    end
    S.builder = fn
    runBuilder()
    if not S.autoLoaded then
        S.autoLoaded = true
        cfgSnapshot()
        Lib.load(S.cfg.auto or "default")
    end
    return Lib
end

function Lib.onRender(fn, onError)
    S.renderHooks[#S.renderHooks + 1] = { fn = fn, onError = onError }
end

function Lib.onStop(fn)
    S.stopHooks[#S.stopHooks + 1] = fn
end

function Lib.setTheme(name)
    if THEMES[name] and name ~= S.theme then UI.pendingTheme = name end
end

function Lib.show(part, visible)
    local grp = ({ watermark = "wm", keybinds = "kb", mascot = "cat", sparkles = "sparkles" })[part]
    if not grp then return end
    UI.hide[grp] = not visible
    UI.moved = true
end

function Lib.ignoreClicks(seconds)
    UI.synthUntil = now() + (seconds or 0.08)
end

function Lib.settings(tab)
    local menu = tab:section("menu", "left")
    local menuKey
    menuKey = menu:keybind({ name = "menu key", flag = "menu_key", default = CFG.toggleKey, callback = function(vk)
        if vk ~= 0 then
            CFG.toggleKey = vk
        elseif menuKey then
            menuKey.set(CFG.toggleKey, true)
        end
    end })
    local names = {}
    for i = 1, #THEME_ORDER do names[i] = THEME_ORDER[i] end
    menu:dropdown({ name = "theme", flag = "theme", options = names, default = S.theme, tip = "changes the whole look!", callback = function(v)
        Lib.setTheme(v)
    end })
    menu:toggle({ name = "watermark", flag = "watermark", default = true, callback = function(v) Lib.show("watermark", v) end })
    menu:toggle({ name = "keybind list", flag = "keylist", default = true, callback = function(v) Lib.show("keybinds", v) end })
    menu:toggle({ name = "mascot", flag = "mascot", default = true, callback = function(v) Lib.show("mascot", v) end })
    menu:toggle({ name = "sparkles", flag = "sparkles", default = true, callback = function(v) Lib.show("sparkles", v) end })

    local cfg = tab:section("config", "right")
    local C = S.cfg
    local nameBox = cfg:textbox({ name = "config name", flag = "__cfg_name", compact = true, default = C.sel ~= "default" and C.sel or "", max = 16, placeholder = "config name...", tip = "name to save under" })
    local list
    local function refill()
        local items = { { text = "default", fav = C.auto == nil } }
        for i = 1, #C.names do items[i + 1] = { text = C.names[i], fav = C.auto == C.names[i] } end
        list.setItems(items)
        list.pick(C.sel)
    end
    list = cfg:list({ name = "__cfg_list", rows = CFG_MAX + 1, rowH = 16, pager = false, pad = 12, stars = true, tip = "click a config to pick it", starTip = "star = load this one on start",
        callback = function(it)
            C.sel = it.text
            nameBox.set(it.text ~= "default" and it.text or "")
            refill()
        end,
        onStar = function(it)
            C.auto = (it.fav and it.text ~= "default") and it.text or nil
            cfgWriteIndex()
            refill()
            say((C.auto or "default") .. " loads on start <3", "good")
        end })
    cfg:buttons({
        { name = "save", tip = "save under the name above", callback = function()
            local name = cfgClean(nameBox.value)
            if name == "" then name = C.sel end
            if name == "default" then
                say("type a name first!", "bad")
            else
                local ok, why = Lib.save(name)
                if ok then
                    nameBox.set(name)
                    refill()
                    say("saved " .. name .. "! <3", "good")
                elseif why == "max" then
                    say("max configs reached", "bad")
                else
                    say("couldn't save..", "bad")
                end
            end
        end },
        { name = "load", tip = "load the picked config", callback = function()
            local name = C.sel
            if Lib.load(name) then
                say("loaded " .. name .. "! <3", "good")
            else
                say("no config yet..", "bad")
            end
        end },
        { name = "delete", tip = "delete the picked config", callback = function()
            local name = C.sel
            if name == "default" then
                say("default can't be deleted", "bad")
            elseif cfgDelete(name) then
                nameBox.set("")
                refill()
                say("deleted " .. name, nil)
            else
                say("nothing to delete..", "bad")
            end
        end },
    })
    refill()
end

function Lib.start()
    if not S.built then Lib.build() end
    pcall(function()
        S.conns[#S.conns + 1] = RunService.RenderStepped:Connect(function()
            if not S.running then return end
            S.fastAt = now()
            S.fastCalls = (S.fastCalls or 0) + 1
            local ok, err = pcall(pollKeysFast, isrbxactive() == true)
            for i = 1, #S.renderHooks do
                local h = S.renderHooks[i]
                local okh, errh = pcall(h.fn)
                if not okh and h.onError then pcall(h.onError, tostring(errh)) end
            end
            if not ok and not S.fastErr then
                S.fastErr = tostring(err)
                print("[kawaii] key poll error: " .. S.fastErr)
            end
        end)
    end)
    S.conns[#S.conns + 1] = UIS.InputBegan:Connect(function(input)
        if not S.running then return end
        local kc = input and input.KeyCode
        if type(kc) ~= "number" then
            local ok, v = pcall(function() return kc.Value end)
            kc = ok and v or nil
        end
        if kc then pcall(onKey, kc) end
    end)
    task.spawn(function()
        if CFG.intro then
            local ok, err = pcall(intro)
            if not ok then print("[kawaii] intro error: " .. tostring(err)) end
            UI.fading = false
            for i = 1, #UI.items do pcall(function() UI.items[i].d.Transparency = UI.items[i].alpha or 1 end) end
        end
        uiLoop()
    end)
end

return Lib
