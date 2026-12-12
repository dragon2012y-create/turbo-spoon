--==================================================
-- DRAGON HUB  |  v.1 (เพิ่มแท็บ เสกตัว)
--  - รันแล้ว UI จะยังไม่ขึ้น
--  - มือถือ: แตะ 3 นิ้วพร้อมกัน 2 ครั้ง เพื่อเปิด/ปิด
--  - คอม: กด RightControl เพื่อเปิด/ปิด
--  - ลากหน้าต่างได้ที่แถบด้านบน หรือไอคอนลูกศร 4 ทาง
--==================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "DragonHubUI"

--------------------------------------------------
-- ลบของเก่าที่อาจรันค้างอยู่
--------------------------------------------------
local parentGui = (gethui and gethui()) or CoreGui
pcall(function()
    for _, n in ipairs({ GUI_NAME, GUI_NAME .. "_Cursor" }) do
        local old = parentGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)
if getgenv and getgenv().DragonHubCleanup then
    pcall(getgenv().DragonHubCleanup)
end

local connections = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

--------------------------------------------------
-- สี / ขนาด
--------------------------------------------------
local C = {
    Bg        = Color3.fromRGB(22, 22, 22),
    Sidebar   = Color3.fromRGB(18, 18, 18),
    Line      = Color3.fromRGB(40, 40, 40),
    TabActive = Color3.fromRGB(34, 34, 34),
    Text      = Color3.fromRGB(235, 235, 235),
    SubText   = Color3.fromRGB(150, 150, 150),
    Red       = Color3.fromRGB(255, 95, 87),
    Yellow    = Color3.fromRGB(254, 188, 46),
    Gray      = Color3.fromRGB(70, 70, 70),
}
local W, H       = 760, 560
local SIDEBAR_W  = 250
local HEADER_H   = 60

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, ch in ipairs(children or {}) do ch.Parent = o end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, t) return new("UIStroke", { Color = col, Thickness = t or 1 }) end

--------------------------------------------------
-- ScreenGui + หน้าต่างหลัก
--------------------------------------------------
local ScreenGui = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, ScreenGui) end
ScreenGui.Parent = parentGui

local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W, H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.Bg,
    BorderSizePixel = 0,
    Visible = false,                 -- รันแล้วยังไม่ขึ้น
    ClipsDescendants = true,
    Parent = ScreenGui,
}, { corner(14), stroke(C.Line, 1) })

-- ย่อ/ขยายให้พอดีจอ (มือถือ)
local UIPrefs = { Size = 100, Locked = false }   -- Size = % ขนาดหน้าต่าง, Locked = ล็อกไม่ให้ลาก
local Scale = new("UIScale", { Parent = Main })
local function updateScale()
    local vp  = workspace.CurrentCamera.ViewportSize
    local fit = math.min((vp.X - 40) / W, (vp.Y - 40) / H)
    local base = math.clamp(fit, 0.45, 1.2)
    -- คูณตามที่ผู้ใช้ปรับ แต่ไม่ให้ใหญ่เกินจอ
    Scale.Scale = math.clamp(base * UIPrefs.Size / 100, 0.3, math.max(fit, 0.3))
end
updateScale()
connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)

--------------------------------------------------
-- แถบซ้าย (Sidebar)
--------------------------------------------------
local Sidebar = new("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, 0),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
    Parent = Main,
})
new("Frame", { -- เส้นแบ่งขวา
    Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ปุ่มไฟ 3 ดวง
local lights = new("Frame", {
    Size = UDim2.fromOffset(70, 14), Position = UDim2.fromOffset(16, 14),
    BackgroundTransparency = 1, Parent = Sidebar,
}, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
local function light(col)
    return new("TextButton", {
        Size = UDim2.fromOffset(13, 13), BackgroundColor3 = col, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, Parent = lights,
    }, { corner(7) })
end
local CloseBtn = light(C.Red)
local MinBtn   = light(C.Yellow)
light(C.Gray)

new("Frame", { -- เส้นใต้ปุ่มไฟ
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 40),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ชื่อสคริปต์
local TitleArea = new("Frame", {
    Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 41),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("TextLabel", {
    Text = "DRAGON HUB V.1", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 22),
    Position = UDim2.fromOffset(20, 24), Parent = TitleArea,
})
new("TextLabel", {
    Text = "🌐", TextSize = 20, BackgroundTransparency = 1,
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -44, 0, 20),
    TextColor3 = C.SubText, Parent = TitleArea,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 111),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- รายการแท็บ
local TabList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -112 - 80), Position = UDim2.fromOffset(0, 120),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    Parent = Sidebar,
}, {
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
})

-- โปรไฟล์ผู้เล่น
local Profile = new("Frame", {
    Size = UDim2.new(1, 0, 0, 80), Position = UDim2.new(0, 0, 1, -80),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("Frame", {
    Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Profile,
})
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(20, 18),
    BackgroundColor3 = C.TabActive, BorderSizePixel = 0, Image = "", Parent = Profile,
}, { corner(22) })
task.spawn(function()
    local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    if ok then Avatar.Image = img end
end)
new("TextLabel", {
    Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(74, 20), Parent = Profile,
})
new("TextLabel", {
    Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 16), Position = UDim2.fromOffset(74, 40), Parent = Profile,
})

--------------------------------------------------
-- ฝั่งขวา: หัวข้อ + พื้นที่เนื้อหา (ว่างไว้ก่อน)
--------------------------------------------------
local Right = new("Frame", {
    Size = UDim2.new(1, -SIDEBAR_W, 1, 0), Position = UDim2.fromOffset(SIDEBAR_W, 0),
    BackgroundTransparency = 1, Parent = Main,
})
local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1, Parent = Right,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Header,
})
local PageTitle = new("TextLabel", {
    Text = "", Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = C.SubText,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(24, 0), Parent = Header,
})

-- ไอคอนลาก (ลูกศร 4 ทาง วาดจากเส้น)
local MoveIcon = new("Frame", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -46, 0.5, -14),
    BackgroundTransparency = 1, Parent = Header,
})
new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })
new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })

local Content = new("Frame", {
    Size = UDim2.new(1, 0, 1, -HEADER_H), Position = UDim2.fromOffset(0, HEADER_H),
    BackgroundTransparency = 1, Parent = Right,
})
-- เส้นแบ่งกลาง ซ้าย | ขวา
new("Frame", {
    Size = UDim2.new(0, 1, 1, -32), Position = UDim2.new(0.5, 0, 0, 16),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, ZIndex = 2, Parent = Content,
})

--------------------------------------------------
-- ระบบแท็บ
--------------------------------------------------
local Tabs, current = {}, nil
local order = 0

local function separator()
    order += 1
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
        LayoutOrder = order, Parent = TabList,
    }, {
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 6),
            BackgroundColor3 = C.Line, BorderSizePixel = 0 }),
    })
end

local function selectTab(tab)
    for _, t in ipairs(Tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        TweenService:Create(t.Button, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        t.Label.TextColor3 = on and C.Text or C.SubText
        t.Icon.TextColor3  = on and C.Text or C.SubText
    end
    current = tab
    PageTitle.Text = tab.Name
end

local function addTab(name, icon)
    order += 1
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.TabActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, LayoutOrder = order, Parent = TabList,
    }, { corner(12) })
    local ic = new("TextLabel", {
        Text = icon, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.SubText,
        BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 52),
        Position = UDim2.fromOffset(14, 0), Parent = btn,
    })
    local lb = new("TextLabel", {
        Text = name, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(52, 0), Parent = btn,
    })

    -- หน้าว่างของแท็บนี้ มีคอลัมน์ซ้าย/ขวาเตรียมไว้ใส่ฟังก์ชันทีหลัง
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        Visible = false, Parent = Content,
    }, { new("UIPadding", {
        PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
    }) })
    local function column(x)
        return new("Frame", {
            Size = UDim2.new(0.5, -16, 0, 0), Position = UDim2.new(x, x == 0 and 0 or 16, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page,
        }, { new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end

    local tab = { Name = name, Button = btn, Label = lb, Icon = ic, Page = page,
                  Left = column(0), Right = column(0.5) }
    table.insert(Tabs, tab)
    connect(btn.MouseButton1Click, function() selectTab(tab) end)
    return tab
end

-- หัวข้อทั้งหมด
-- ถ้าจะเพิ่มทีหลัง ใช้แบบนี้:
--   T.ชื่อ = addTab("ชื่อหัวข้อ", "ไอคอน")
--   separator()          -- เส้นคั่น
local T = {}
T.Home = addTab("หน้าหลัก", "🏠")
T.Feed = addTab("โยนอาหารให้สัตว์", "🍖")
T.Workout = addTab("ออกกำลังกาย", "💪")
T.Spawn = addTab("เสกตัว", "✨")
T.Settings = addTab("การตั้งค่า", "⚙️")
selectTab(T.Home)

--------------------------------------------------
-- ชิ้นส่วน UI: การ์ด / สวิตช์ / สไลเดอร์ / ช่องสี
--------------------------------------------------
local CARD_BG  = Color3.fromRGB(27, 27, 27)
local TRACK    = Color3.fromRGB(45, 45, 45)
local RAINBOW  = (function()
    local k = {}
    for i = 0, 6 do
        table.insert(k, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
    end
    return ColorSequence.new(k)
end)()

local function card(tab, side, title)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = CARD_BG, BorderSizePixel = 0, Parent = tab[side],
    }, {
        corner(12), stroke(C.Line, 1),
        new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    new("TextLabel", {
        Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0, Parent = f,
    })
    return { Frame = f, Page = tab.Page, Order = 0 }
end

local function nextOrder(cd) cd.Order += 1 return cd.Order end

-- สวิตช์เปิด/ปิด
local function toggle(cd, text, default, onChange)
    local row = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -60, 1, 0), Parent = row,
    })
    -- ช่องติ๊ก (checkbox): ติ๊กแล้วช่องเป็นสีขาวและมีเครื่องหมายถูก
    local box = new("Frame", {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -24, 0.5, -12),
        BackgroundColor3 = TRACK, BorderSizePixel = 0, Parent = row,
    }, { corner(6) })
    local boxStroke = stroke(Color3.fromRGB(90, 90, 90), 1.5)
    boxStroke.Parent = box
    local CHECK_COL = Color3.fromRGB(20, 20, 20)
    local function checkArm(size, pos, rot)
        return new("Frame", {
            Size = size, Position = pos, Rotation = rot, AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = CHECK_COL, BorderSizePixel = 0, Visible = false, Parent = box,
        }, { corner(2) })
    end
    local armShort = checkArm(UDim2.fromOffset(3, 8),  UDim2.fromOffset(8, 14),  45)   -- ขีดสั้น "\"
    local armLong  = checkArm(UDim2.fromOffset(3, 14), UDim2.fromOffset(15, 12), -45)  -- ขีดยาว "/"

    local value = default
    local function set(v)
        value = v
        local ti = TweenInfo.new(0.12)
        TweenService:Create(box, ti, {
            BackgroundColor3 = v and Color3.fromRGB(235, 235, 235) or TRACK,
        }):Play()
        TweenService:Create(boxStroke, ti, {
            Color = v and Color3.fromRGB(235, 235, 235) or Color3.fromRGB(90, 90, 90),
        }):Play()
        armShort.Visible = v
        armLong.Visible  = v
        onChange(v)
    end
    connect(row.MouseButton1Click, function() set(not value) end)
    set(default)
    return set
end

-- สไลเดอร์ (rainbowBar = true จะเป็นแถบสีรุ้งไว้เลือกสี)
local function slider(cd, text, minV, maxV, default, fmt, onChange, rainbowBar)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 0, 18), Parent = holder,
    })
    local valLb = new("TextLabel", {
        Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(56, 18), Position = UDim2.new(1, -56, 0, 0), Parent = holder,
    })
    local bar = new("Frame", {
        Size = UDim2.new(1, -12, 0, 8), Position = UDim2.fromOffset(6, 30),
        BackgroundColor3 = rainbowBar and Color3.new(1, 1, 1) or TRACK,
        BorderSizePixel = 0, Parent = holder,
    }, { corner(4) })
    local fill
    if rainbowBar then
        new("UIGradient", { Color = RAINBOW, Parent = bar })
    else
        fill = new("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(200, 200, 200),
            BorderSizePixel = 0, Parent = bar,
        }, { corner(4) })
    end
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Parent = bar,
    }, { corner(9), stroke(Color3.fromRGB(20, 20, 20), 2) })
    -- พื้นที่แตะใหญ่ขึ้น กดง่ายบนมือถือ
    local hit = new("TextButton", {
        Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 16, 0, 32),
        Position = UDim2.fromOffset(-8, -12), Parent = bar,
    })

    local function set(v, silent)
        v = math.clamp(math.floor(v + 0.5), minV, maxV)
        local a = (v - minV) / (maxV - minV)
        knob.Position = UDim2.fromScale(a, 0.5)
        if fill then fill.Size = UDim2.fromScale(a, 1) end
        valLb.Text = fmt(v)
        if not silent then onChange(v) end
    end
    local function fromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(minV + a * (maxV - minV))
    end

    local active
    connect(hit.InputBegan, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        active = i
        cd.Page.ScrollingEnabled = false
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputChanged, function(i)
        if not active then return end
        if active.UserInputType == Enum.UserInputType.Touch then
            if i ~= active then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputEnded, function(i)
        if active and (i == active or i.UserInputType == Enum.UserInputType.MouseButton1) then
            active = nil
            cd.Page.ScrollingEnabled = true
        end
    end)

    set(default, true)
    return set
end

--------------------------------------------------
-- เคอร์เซอร์เมาส์
--------------------------------------------------
local Cursor = {
    Enabled = false,                 -- รันแล้วปิดไว้ก่อน
    Color   = Color3.new(1, 1, 1),
    Rainbow = false,
    Speed   = 3,
    Size    = 32,
}

local CursorGui = new("ScreenGui", {
    Name = GUI_NAME .. "_Cursor", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 1000, Parent = parentGui,
})
local CursorImg = new("ImageLabel", {
    Image = "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(64, 64), Visible = false, ZIndex = 10, Parent = CursorGui,
})

local CursorCard = card(T.Settings, "Left", "เคอร์เซอร์เมาส์")

toggle(CursorCard, "เปิดเคอร์เซอร์", false, function(v)
    Cursor.Enabled = v
    -- แสดงเคอร์เซอร์เฉพาะตอนเปิดใช้งาน และ UI เปิดอยู่เท่านั้น
    CursorImg.Visible = v and Main.Visible
    if not (v and Main.Visible) then UserInputService.MouseIconEnabled = true end
end)

-- แถว "สี" + วงกลมแสดงสีปัจจุบัน
local colorRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
    LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
})
new("TextLabel", {
    Text = "สี", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 1, 0), Parent = colorRow,
})
local Preview = new("Frame", {
    Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -22, 0, 0),
    BackgroundColor3 = Cursor.Color, BorderSizePixel = 0, Parent = colorRow,
}, { corner(11), stroke(C.Line, 1) })

-- ช่องสีสำเร็จรูป + สายรุ้ง
local swatchGrid = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
}, { new("UIGridLayout", {
    CellSize = UDim2.fromOffset(26, 26), CellPadding = UDim2.fromOffset(7, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}) })

local PRESETS = {
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 60, 60),  Color3.fromRGB(255, 150, 40),
    Color3.fromRGB(255, 230, 50),  Color3.fromRGB(60, 220, 90),  Color3.fromRGB(50, 220, 230),
    Color3.fromRGB(60, 120, 255),  Color3.fromRGB(150, 80, 255), Color3.fromRGB(255, 90, 200),
    Color3.fromRGB(120, 120, 120), Color3.fromRGB(10, 10, 10),
}
local swatchStrokes = {}
local function markSwatch(sel)
    for s, st in pairs(swatchStrokes) do
        st.Color = (s == sel) and Color3.new(1, 1, 1) or C.Line
        st.Thickness = (s == sel) and 2 or 1
    end
end
local function makeSwatch(col, isRainbow, order)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = isRainbow and Color3.new(1, 1, 1) or col,
        LayoutOrder = order, Parent = swatchGrid,
    }, { corner(13) })
    if isRainbow then new("UIGradient", { Color = RAINBOW, Rotation = 45, Parent = b }) end
    swatchStrokes[b] = stroke(C.Line, 1)
    swatchStrokes[b].Parent = b
    connect(b.MouseButton1Click, function()
        Cursor.Rainbow = isRainbow
        if not isRainbow then Cursor.Color = col end
        markSwatch(b)
    end)
    return b
end
local firstSwatch
for i, col in ipairs(PRESETS) do
    local b = makeSwatch(col, false, i)
    if i == 1 then firstSwatch = b end
end
makeSwatch(nil, true, #PRESETS + 1)   -- ช่องสายรุ้ง
markSwatch(firstSwatch)

-- เลือกสีเองได้ทุกสีจากแถบสีรุ้ง
slider(CursorCard, "ปรับสีเอง", 0, 360, 0, function(v) return v .. "°" end, function(v)
    Cursor.Rainbow = false
    Cursor.Color = Color3.fromHSV(v / 360, 1, 1)
    markSwatch(nil)
end, true)

slider(CursorCard, "ความเร็วสายรุ้ง", 1, 10, Cursor.Speed, tostring, function(v)
    Cursor.Speed = v
end)

slider(CursorCard, "ขนาด", 16, 64, Cursor.Size, function(v) return v .. "px" end, function(v)
    Cursor.Size = v
end)

connect(game:GetService("RunService").RenderStepped, function()
    local col = Cursor.Rainbow
        and Color3.fromHSV((os.clock() * Cursor.Speed * 0.1) % 1, 1, 1)
        or Cursor.Color
    Preview.BackgroundColor3 = col
    -- ถ้า UI ถูกปิด -> ซ่อนเคอร์เซอร์ที่เราทำ และคืนเคอร์เซอร์เดิมของเกม
    if not (Cursor.Enabled and Main.Visible) then
        if CursorImg.Visible then CursorImg.Visible = false end
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
        return
    end
    CursorImg.Visible = true
    UserInputService.MouseIconEnabled = false
    local pos = UserInputService:GetMouseLocation()
    CursorImg.Position = UDim2.fromOffset(pos.X, pos.Y)
    CursorImg.Size = UDim2.fromOffset(Cursor.Size * 2, Cursor.Size * 2)
    CursorImg.ImageColor3 = col
end)

--------------------------------------------------
-- กันโปรดีดออกแมพ (Anti-Fling)
--------------------------------------------------
local RunService = game:GetService("RunService")

local AntiFling = {
    Enabled    = true,    -- รันแล้วเปิดไว้เลย
    MaxLinear  = 300,     -- ความเร็วเกินนี้ = โดนดีด
    MaxAngular = 100,     -- หมุนเร็วเกินนี้ = โดนดีด
    LastSafe   = nil,     -- ตำแหน่งปลอดภัยล่าสุด
    LastSave   = 0,
    Hum        = nil,
}

local function getChar()
    local ch   = LocalPlayer.Character
    local hum  = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    return hum, root
end

-- ปิดท่าล้ม/แร็กดอลตอนเปิดระบบ เพื่อไม่ให้ตัวเราม้วนไปกับแรงดีด
local function setRagdollStates(hum, enabled)
    if not hum then return end
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled) end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled) end)
end

local function setAntiFling(v)
    AntiFling.Enabled  = v
    AntiFling.LastSafe = nil
    AntiFling.Hum      = nil
    local hum = getChar()
    setRagdollStates(hum, not v)
end

-- 1) ไม่ชนผู้เล่นคนอื่น (ฝั่งเรา) คนที่พุ่งมาจะทะลุตัวเราแทนที่จะดีดเรา
connect(RunService.Stepped, function()
    if not AntiFling.Enabled then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- 2) ถ้าโดนดีดแรงผิดปกติ -> หยุดความเร็ว + วาร์ปกลับตำแหน่งปลอดภัย
connect(RunService.Heartbeat, function()
    if not AntiFling.Enabled then return end
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 then return end

    if hum ~= AntiFling.Hum then
        AntiFling.Hum = hum
        AntiFling.LastSafe = nil
        setRagdollStates(hum, false)
    end

    local lin = root.AssemblyLinearVelocity.Magnitude
    local ang = root.AssemblyAngularVelocity.Magnitude
    local fellOut = root.Position.Y < workspace.FallenPartsDestroyHeight + 30

    if lin > AntiFling.MaxLinear or ang > AntiFling.MaxAngular or fellOut then
        root.AssemblyLinearVelocity  = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if AntiFling.LastSafe then
            root.CFrame = AntiFling.LastSafe
        end
        return
    end

    local now = os.clock()
    if now - AntiFling.LastSave > 0.2 and lin < AntiFling.MaxLinear * 0.5 then
        AntiFling.LastSave = now
        AntiFling.LastSafe = root.CFrame
    end
end)

local AntiCard = card(T.Settings, "Right", "กันโปรดีดออกแมพ")
toggle(AntiCard, "เปิดกันโปรดีดออกแมพ", true, setAntiFling)
new("TextLabel", {
    Text = "กันคนอื่นหวี่ง/ดีดเราออกแมพ ถ้าโดนแรงผิดปกติจะหยุดตัวและพากลับจุดเดิม",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AntiCard), Parent = AntiCard.Frame,
})

--------------------------------------------------
-- ปรับ UI: ขนาด + ล็อก/ปลดล็อกตำแหน่ง
--------------------------------------------------
local UICard = card(T.Settings, "Right", "ปรับ UI")

-- ขนาดจะมีผลตอนปล่อยนิ้ว/เมาส์ (กันสไลเดอร์สั่นเพราะหน้าต่างขยายตามระหว่างลาก)
local pendingSize
slider(UICard, "ขนาด UI", 50, 150, UIPrefs.Size, function(v) return v .. "%" end, function(v)
    pendingSize = v
end)
connect(UserInputService.InputEnded, function(i)
    if pendingSize and (i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch) then
        UIPrefs.Size = pendingSize
        pendingSize = nil
        updateScale()
    end
end)

toggle(UICard, "ล็อก UI (ห้ามลากย้าย)", false, function(v)
    UIPrefs.Locked = v
end)

--------------------------------------------------
-- AFK: กันเด้งออกเซิร์ฟ (Roblox เตะคนที่ไม่ขยับประมาณ 20 นาที)
--------------------------------------------------
local AFK = { Enabled = true }   -- รันแล้วเปิดไว้เลย

connect(LocalPlayer.Idled, function()
    if not AFK.Enabled then return end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

local AFKCard = card(T.Settings, "Right", "AFK")
toggle(AFKCard, "เปิดกันเด้งออกเซิร์ฟ", true, function(v)
    AFK.Enabled = v
end)
new("TextLabel", {
    Text = "ยืน AFK ได้นาน ๆ โดยไม่โดนเตะเพราะไม่ขยับ (กันได้เฉพาะระบบเตะของ Roblox)",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AFKCard), Parent = AFKCard.Frame,
})

--------------------------------------------------
-- โยนอาหารให้สัตว์: โยนอาหารอัตโนมัติ (มิเตอร์เต็ม 100%)
--  วิธีทำงาน (ตามโค้ดเกม ThrowController / ThrowMeter):
--   1) เดินข้าม CrossLine ใน StarterArea -> เกมเริ่มโยนเอง (ต้องรอ ThrowReadyAt หมดคูลดาวน์)
--   2) มิเตอร์วิ่งขึ้นลง ค่าสูงสุด = 1.0 (เต็ม) ที่เวลา HalfPeriod -> สคริปต์กดโยนตอนนั้นพอดี
--   3) ส่งผลผ่าน Throw_Resolve ตามปกติ ไม่ได้ยิง Remote เอง
--------------------------------------------------
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AutoThrow = {
    Enabled  = false,
    Alive    = true,
    LastTry  = 0,
    Count    = 0,        -- จำนวนครั้งที่ส่งตัวละครไปโยน
    Status   = "ปิดอยู่",
    Hooked   = false,
    Math     = nil,
    Meter    = nil,
    OrigPos  = nil,
    Half     = 1.1,
}

local function safeRequire(inst)
    if not inst then return nil end
    local ok, res = pcall(require, inst)
    return ok and res or nil
end

local function findController(name)
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local client = ps and ps:FindFirstChild("Client")
    local ctrls = client and client:FindFirstChild("Controllers")
    return ctrls and ctrls:FindFirstChild(name)
end

-- ติดตั้ง/ถอด ตัวทำให้มิเตอร์เต็ม
local function installMeterHook()
    if AutoThrow.Hooked then return true end
    local shared  = ReplicatedStorage:FindFirstChild("Shared")
    local mathMod = shared and shared:FindFirstChild("ThrowMeterMath")
    local M     = safeRequire(mathMod)
    local Meter = safeRequire(findController("ThrowMeter"))
    if not (M and Meter and M.Position and M.HalfPeriod) then return false end

    AutoThrow.Math, AutoThrow.Meter = M, Meter
    AutoThrow.OrigPos = M.Position
    local okH, half = pcall(M.HalfPeriod)
    AutoThrow.Half = (okH and type(half) == "number") and half or 1.1

    -- ช่วงเวลาที่มิเตอร์ถึงจุดสูงสุด (ค่า 1.0) -> ใช้ค่าเต็มเลย กันค่าเพี้ยนจากเฟรมกระตุก
    M.Position = function(t)
        local v = AutoThrow.OrigPos(t)
        if AutoThrow.Enabled and t >= AutoThrow.Half - 0.04 and t <= AutoThrow.Half + 0.4 then
            return 1
        end
        return v
    end
    AutoThrow.Hooked = true
    return true
end

local function removeMeterHook()
    if not AutoThrow.Hooked then return end
    pcall(function() AutoThrow.Math.Position = AutoThrow.OrigPos end)
    pcall(function() AutoThrow.Meter.TestAutoTap = nil end)
    AutoThrow.Hooked = false
end

local function setAutoThrow(v)
    if v then
        if not installMeterHook() then
            AutoThrow.Status = "หาโค้ดมิเตอร์ของเกมไม่เจอ"
        else
            -- เกมจะกดโยนให้อัตโนมัติเมื่อมิเตอร์ถึงจุดสูงสุด
            AutoThrow.Meter.TestAutoTap = AutoThrow.Half + 0.05
            AutoThrow.Status = "กำลังทำงาน"
        end
    else
        removeMeterHook()
        AutoThrow.Status = "ปิดอยู่"
    end
    AutoThrow.Enabled = v
end

-- ส่งตัวละครไปข้าม CrossLine เพื่อเริ่มโยนรอบใหม่
local function autoThrowStep()
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 or root.Anchored then return end

    -- กำลังโยน / เปิดหน้าต่างอื่นอยู่ ไม่ทำอะไร
    if LocalPlayer.PlayerGui:FindFirstChild("ThrowSequence") then
        AutoThrow.Status = "กำลังโยน..."
        return
    end
    local cs = safeRequire(findController("ClientState"))
    if cs and (cs.Busy or cs.OfflineOpen) then return end

    -- คูลดาวน์ฝั่งเซิร์ฟเวอร์
    local readyAt = LocalPlayer:GetAttribute("ThrowReadyAt")
    if type(readyAt) == "number" then
        local left = readyAt - workspace:GetServerTimeNow()
        if left > 0.3 then
            AutoThrow.Status = ("รอโยนได้ใน %d วิ"):format(math.ceil(left))
            return
        end
    end

    if os.clock() - AutoThrow.LastTry < 3 then return end

    local area = workspace:FindFirstChild("StarterArea")
    if not area then AutoThrow.Status = "ไม่พบ StarterArea" return end
    local cross = area:FindFirstChild("CrossLine")
    local lineZ = cross and cross.Position.Z or (area.Position.Z + area.Size.Z / 2)

    AutoThrow.LastTry = os.clock()
    AutoThrow.Count += 1
    AutoThrow.Status = "กำลังไปโยน..."

    local y = area.Position.Y + area.Size.Y / 2 + hum.HipHeight + root.Size.Y / 2 + 0.1
    -- วางหลังเส้น 3 studs แล้วให้เดินข้ามเส้นเอง เหมือนผู้เล่นจริง
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.lookAt(Vector3.new(area.Position.X, y, lineZ + 3),
                                Vector3.new(area.Position.X, y, lineZ - 10))
    hum:MoveTo(Vector3.new(area.Position.X, y, lineZ - 8))
end

task.spawn(function()
    while AutoThrow.Alive do
        task.wait(0.5)
        if AutoThrow.Enabled then
            local ok, err = pcall(autoThrowStep)
            if not ok then AutoThrow.Status = "ผิดพลาด: " .. tostring(err) end
        end
    end
end)

local FeedCard = card(T.Feed, "Left", "โยนอาหารอัตโนมัติ")
local setTrainToggle   -- ประกาศไว้ก่อน (สร้างทีหลังในแท็บออกกำลังกาย) ใช้ปิดอีกฝั่งเวลาเปิดอันนี้
local setFeedToggle
setFeedToggle = toggle(FeedCard, "โยนอาหารอัตโนมัติ", false, function(v)
    -- โยนกับออกกำลังกายใช้ตัวละครร่วมกัน เปิดพร้อมกันไม่ได้ จึงปิดอีกฝั่งให้
    if v and setTrainToggle then setTrainToggle(false) end
    setAutoThrow(v)
end)
local FeedStatus = new("TextLabel", {
    Text = "สถานะ: ปิดอยู่", Font = Enum.Font.GothamMedium, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
    LayoutOrder = nextOrder(FeedCard), Parent = FeedCard.Frame,
})
new("TextLabel", {
    Text = "โยนวนไปเรื่อย ๆ โดยกดตอนมิเตอร์เต็ม 100% (+พลังสูงสุด) ทุกครั้ง ตัวละครจะถูกพาไปข้ามเส้นโยนเองเมื่อคูลดาวน์หมด",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 48), LayoutOrder = nextOrder(FeedCard), Parent = FeedCard.Frame,
})
connect(RunService.Heartbeat, function()
    local txt = "สถานะ: " .. AutoThrow.Status .. (AutoThrow.Enabled and ("  |  รอบที่ " .. AutoThrow.Count) or "")
    if FeedStatus.Text ~= txt then FeedStatus.Text = txt end
end)

--------------------------------------------------
-- ออกกำลังกาย: ออกกำลังกายอัตโนมัติ + กด x2 อัตโนมัติ
--  ออกกำลังกายอัตโนมัติ (ตามโค้ด TrainingController):
--   - เกมเริ่มออกกำลังกายเองเมื่อยืนบน TrainingSpot ในแปลงของเรา (ต้องซื้อบาร์ Stand >= 1 แล้ว)
--   - พอจบรอบ สคริปต์พาตัวละครออกจากจุดแล้วกลับมายืนใหม่ เพื่อให้เกมเริ่มรอบใหม่
--  กด x2 อัตโนมัติ:
--   - ตอนออกกำลังกาย เกมจะสร้างปุ่ม TapBonus (x2) ใน TapBonusLayer สคริปต์กดปุ่มนั้นให้เอง
--------------------------------------------------
local GuiService = game:GetService("GuiService")
local PGui = LocalPlayer:WaitForChild("PlayerGui")

local AutoTrain = { Enabled = false, Alive = true, LastTry = 0, Count = 0, Status = "ปิดอยู่" }
local AutoX2    = { Enabled = false, Count = 0, Status = "ปิดอยู่" }

-- เกมสร้างจุดออกกำลังกายฝั่ง client ที่ workspace.LocalPlotProps.TrainingArea (ไม่ได้อยู่ใน workspace.Plots)
local function getTrainingSpot()
    local props = workspace:FindFirstChild("LocalPlotProps")
    local area  = props and props:FindFirstChild("TrainingArea")
    if area then
        local spot = area:FindFirstChild("TrainingSpot") or area.PrimaryPart
            or area:FindFirstChildWhichIsA("BasePart", true)
        if spot then return spot end
    end
    -- สำรอง: หาในแปลงของเราโดยตรง
    local plots = workspace:FindFirstChild("Plots")
    local idx   = LocalPlayer:GetAttribute("PlotIndex")
    local plot  = plots and idx and plots:FindFirstChild(tostring(idx))
    return plot and plot:FindFirstChild("TrainingSpot", true)
end

-- เกมนับว่า "ยืนอยู่บนจุด" เมื่ออยู่ในรัศมีนี้ และสูงกว่าจุด -2..8 studs
local function standingOnSpot(root, spot)
    local r = math.min(spot.Size.Y, spot.Size.Z) / 2 * 0.64
    local d = root.Position - spot.Position
    return Vector3.new(d.X, 0, d.Z).Magnitude <= r and d.Y > -2 and d.Y < 8
end

local function autoTrainStep()
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 or root.Anchored then return end

    local cs = safeRequire(findController("ClientState"))
    if cs and cs.Busy == "Training" or PGui:FindFirstChild("TrainingSequence") then
        AutoTrain.Status = "กำลังออกกำลังกาย..."
        return
    end
    if cs and (cs.Busy or cs.OfflineOpen) then return end

    -- ต้องซื้อบาร์ดึงข้อก่อน (Stand >= 1)
    local dc = safeRequire(findController("DataController"))
    if dc then
        local ok, stand = pcall(function() return dc:Get("Stand") end)
        if ok and (tonumber(stand) or 0) < 1 then
            AutoTrain.Status = "ยังไม่ได้ซื้อบาร์ดึงข้อ"
            return
        end
    end

    if os.clock() - AutoTrain.LastTry < 4 then return end

    local spot = getTrainingSpot()
    if not spot then AutoTrain.Status = "ไม่พบจุดออกกำลังกาย" return end

    AutoTrain.LastTry = os.clock()
    AutoTrain.Count += 1
    AutoTrain.Status = "กำลังไปออกกำลังกาย..."

    -- ถ้ายืนบนจุดอยู่แล้ว (เกมไม่เริ่มรอบใหม่ให้) ให้ก้าวออกก่อนแล้วค่อยกลับมา
    if standingOnSpot(root, spot) then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = CFrame.new(spot.Position + Vector3.new(7, 3, 0))
        task.wait(0.8)
        if not AutoTrain.Enabled then return end
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(spot.Position.X, spot.Position.Y + 3, spot.Position.Z)
end

task.spawn(function()
    while AutoTrain.Alive do
        task.wait(0.5)
        if AutoTrain.Enabled then
            local ok, err = pcall(autoTrainStep)
            if not ok then AutoTrain.Status = "ผิดพลาด: " .. tostring(err) end
        end
    end
end)

local function setAutoTrain(v)
    AutoTrain.Enabled = v
    AutoTrain.Status  = v and "กำลังทำงาน" or "ปิดอยู่"
end

-- ---------- กด x2 ----------
local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)

local function pressOnce(btn, method)
    if method == 1 then
        if typeof(firesignal) ~= "function" then return end
        pcall(firesignal, btn.Activated)
    elseif method == 2 then
        if not VIM then return end
        local sg    = btn:FindFirstAncestorOfClass("ScreenGui")
        local inset = (sg and sg.IgnoreGuiInset) and Vector2.zero or GuiService:GetGuiInset()
        local p     = btn.AbsolutePosition + btn.AbsoluteSize / 2 + inset
        pcall(function()
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
            task.wait(0.05)
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
        end)
    elseif method == 3 then
        if typeof(getconnections) ~= "function" then return end
        pcall(function()
            for _, c in ipairs(getconnections(btn.Activated)) do
                if c.Fire then c:Fire() elseif c.Function then c.Function() end
            end
        end)
    end
end

local function claimBonus(btn)
    task.wait(0.3 + math.random() * 0.3)       -- รอปุ่มเด้งขึ้นมาก่อน + หน่วงนิดหน่อยเหมือนคนกด
    for method = 1, 3 do
        if not (AutoX2.Enabled and btn.Parent) then break end
        pressOnce(btn, method)
        AutoX2.Status = "กดแล้ว (วิธี " .. method .. ")"
        task.wait(0.4)
        if not btn.Parent then break end         -- ปุ่มหายไป = เกมรับการกดแล้ว
    end
    AutoX2.Count += 1
end

local function isBonusButton(d)
    return d.Name == "TapBonus" and d:IsA("GuiButton") and d.Parent and d.Parent.Name == "TapBonusLayer"
end

connect(PGui.DescendantAdded, function(d)
    if AutoX2.Enabled and isBonusButton(d) then task.spawn(claimBonus, d) end
end)

local function setAutoX2(v)
    AutoX2.Enabled = v
    AutoX2.Status  = v and "รอปุ่ม x2..." or "ปิดอยู่"
    if v then   -- ถ้ามีปุ่มค้างอยู่ก่อนเปิดสวิตช์ ก็กดให้ด้วย
        task.spawn(function()
            for _, d in ipairs(PGui:GetDescendants()) do
                if isBonusButton(d) then task.spawn(claimBonus, d) end
            end
        end)
    end
end

-- ---------- การ์ดในแท็บออกกำลังกาย ----------
local WorkCard = card(T.Workout, "Left", "ออกกำลังกายอัตโนมัติ")
setTrainToggle = toggle(WorkCard, "ออกกำลังกายอัตโนมัติ", false, function(v)
    if v then setFeedToggle(false) end
    setAutoTrain(v)
end)
local WorkStatus = new("TextLabel", {
    Text = "สถานะ: ปิดอยู่", Font = Enum.Font.GothamMedium, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
    LayoutOrder = nextOrder(WorkCard), Parent = WorkCard.Frame,
})
new("TextLabel", {
    Text = "ไปยืนที่จุดออกกำลังกายในแปลงของเราให้เอง และเริ่มรอบใหม่ต่อเนื่อง (ต้องซื้อบาร์ดึงข้อแล้ว) ใช้พร้อมโยนอาหารอัตโนมัติไม่ได้ จะปิดอีกอันให้เอง",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 62), LayoutOrder = nextOrder(WorkCard), Parent = WorkCard.Frame,
})

local X2Card = card(T.Workout, "Left", "กด x2 อัตโนมัติ")
toggle(X2Card, "กด x2 อัตโนมัติ", false, setAutoX2)
local X2Status = new("TextLabel", {
    Text = "สถานะ: ปิดอยู่", Font = Enum.Font.GothamMedium, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
    LayoutOrder = nextOrder(X2Card), Parent = X2Card.Frame,
})
new("TextLabel", {
    Text = "ตอนออกกำลังกายมีปุ่ม x2 เด้งขึ้นมา สคริปต์จะกดให้ทันที (ใช้คู่กับออกกำลังกายอัตโนมัติหรือออกกำลังกายเองก็ได้)",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 48), LayoutOrder = nextOrder(X2Card), Parent = X2Card.Frame,
})

connect(RunService.Heartbeat, function()
    local t1 = "สถานะ: " .. AutoTrain.Status .. (AutoTrain.Enabled and ("  |  รอบที่ " .. AutoTrain.Count) or "")
    if WorkStatus.Text ~= t1 then WorkStatus.Text = t1 end
    local t2 = "สถานะ: " .. AutoX2.Status .. (AutoX2.Enabled and ("  |  กดไปแล้ว " .. AutoX2.Count .. " ครั้ง") or "")
    if X2Status.Text ~= t2 then X2Status.Text = t2 end
end)

--------------------------------------------------
-- เสกตัว: เสกสัตว์ลงสวนของเรา (เห็นเฉพาะเราคนเดียว) + ปรับน้ำหนักกิโลได้
--  - สร้างตัวสัตว์ "ฝั่งเรา" เท่านั้น เซิร์ฟเวอร์ไม่รู้ คนอื่นไม่เห็น
--    ไม่ใช่สัตว์จริงในเซฟ ไม่มีรายได้ ออกเกมแล้วหาย
--  - เกมคิดน้ำหนัก = น้ำหนักพื้นฐานของสัตว์ x (ขนาด)^3 (Mutations.Weight)
--    สคริปต์เลยย้อนคำนวณ ขนาด = (กิโลที่ตั้ง / น้ำหนักพื้นฐาน)^(1/3)
--------------------------------------------------
do
  local okBlock, errBlock = pcall(function()
    local CollectionService = game:GetService("CollectionService")

    local Folder = Instance.new("Folder")
    Folder.Name = "DragonSpawned"
    Folder.Parent = workspace
    table.insert(connections, { Disconnect = function() pcall(function() Folder:Destroy() end) end })

    local function getMod(folderName, modName)
        local f = ReplicatedStorage:FindFirstChild(folderName)
        return safeRequire(f and f:FindFirstChild(modName))
    end
    -- รายชื่อสัตว์ทั้งหมดในเกม {ชื่อโมเดล, ชื่อที่โชว์, โซน, น้ำหนักพื้นฐาน กก. (0 = ไม่ทราบ ใช้ 1)}
    local ANIMALS = {
        {"Snail", "Snail", "Forest", 0.025},
        {"Frog", "Frog", "Forest", 0.03},
        {"Bunny", "Bunny", "Forest", 1.8},
        {"Owl", "Owl", "Forest", 1.4},
        {"Kookaburra", "Kookaburra", "Forest", 0.35},
        {"Badger", "Badger", "Forest", 12},
        {"Cow", "Cow", "Forest", 700},
        {"Pony", "Pony", "Forest", 300},
        {"Ostrich", "Ostrich", "Savana", 110},
        {"Quokka", "Quokka", "Savana", 3},
        {"Giraffee", "Giraffe", "Savana", 1100},
        {"Hyena", "Hyena", "Savana", 60},
        {"Zebra", "Zebra", "Savana", 350},
        {"Aardvark", "Aardvark", "Savana", 60},
        {"Elephant", "Elephant", "Savana", 5000},
        {"Lion", "Lion", "Savana", 190},
        {"Hamster", "Hamster", "Desert", 0.12},
        {"StymphalianBird", "Vulture", "Desert", 4},
        {"Emu", "Emu", "Desert", 40},
        {"Snake", "Snake", "Desert", 2.5},
        {"Dingo", "Dingo", "Desert", 16},
        {"Jackal", "Jackal", "Desert", 10},
        {"Horse", "Horse", "Desert", 500},
        {"Kangaroo", "Kangaroo", "Desert", 60},
        {"Lizard", "Lizard", "Jungle", 0.3},
        {"Bat", "Bat", "Jungle", 0.05},
        {"Parrot", "Parrot", "Jungle", 0.9},
        {"Koala", "Koala", "Jungle", 9},
        {"Cobra", "Cobra", "Jungle", 6},
        {"Crocodile", "Crocodile", "Jungle", 500},
        {"Tiger", "Tiger", "Jungle", 220},
        {"Gorilla", "Gorilla", "Jungle", 160},
        {"Crab", "Crab", "Ocean", 0.5},
        {"Turtle", "Turtle", "Ocean", 150},
        {"Jellyfish", "Jellyfish", "Ocean", 2},
        {"GoblinShark", "Goblin Shark", "Ocean", 200},
        {"Seahorse", "Seahorse", "Ocean", 0.008},
        {"MantisShrimp", "Mantis Shrimp", "Ocean", 0.1},
        {"LeafySeaDragon", "Leafy Sea Dragon", "Ocean", 0.08},
        {"Seal", "Seal", "Ocean", 120},
        {"Llama", "Llama", "Mountains", 130},
        {"GuiennaPig", "Guinea Pig", "Mountains", 1},
        {"Roc", "Roc", "Mountains", 1500},
        {"Capybara", "Capybara", "Mountains", 50},
        {"Thunderbird", "Thunderbird", "Mountains", 400},
        {"Bull", "Bull", "Mountains", 900},
        {"Yak", "Yak", "Mountains", 700},
        {"Griffin", "Griffin", "Mountains", 600},
        {"HoneyBadger", "Honey Badger", "Taiga", 10},
        {"Cockatrice", "Cockatrice", "Taiga", 30},
        {"Caracal", "Caracal", "Taiga", 14},
        {"Wolf", "Wolf", "Taiga", 45},
        {"Jackalope", "Jackalope", "Taiga", 3},
        {"Bear", "Bear", "Taiga", 300},
        {"Kitsune", "Kitsune", "Taiga", 8},
        {"Fenrir", "Fenrir", "Taiga", 800},
        {"GoldenRetriver", "Husky", "Winter", 32},
        {"Goat", "Goat", "Winter", 60},
        {"Tanuki", "Tanuki", "Winter", 6},
        {"Caladrius", "Caladrius", "Winter", 2},
        {"Polar Bear", "Polar Bear", "Winter", 0},
        {"Mamoth", "Mammoth", "Winter", 6000},
        {"Lindworm", "Lindworm", "Winter", 900},
        {"SaberToothedTiger", "Sabertooth Tiger", "Winter", 300},
        {"Pterodactyl", "Pterodactyl", "PrehistoricForest", 20},
        {"Triceratops", "Triceratops", "PrehistoricForest", 8000},
        {"Dimetrodon", "Dimetrodon", "PrehistoricForest", 200},
        {"Gallimimus", "Gallimimus", "PrehistoricForest", 450},
        {"Brachiosaurus", "Brachiosaurus", "PrehistoricForest", 40000},
        {"Spinosaurus", "Spinosaurus", "PrehistoricForest", 7000},
        {"T-Rex", "T-Rex", "PrehistoricForest", 0},
        {"Velicoraptor", "Velociraptor", "PrehistoricForest", 15},
        {"Anglerfish", "Anglerfish", "DeepWaters", 25},
        {"Swordfish", "Swordfish", "DeepWaters", 200},
        {"Shark", "Shark", "DeepWaters", 1000},
        {"Whale", "Whale", "DeepWaters", 40000},
        {"Megalodon", "Megalodon", "DeepWaters", 50000},
        {"Mosasaurus", "Mosasaurus", "DeepWaters", 15000},
        {"Kraken", "Kraken", "DeepWaters", 20000},
        {"Plesiosaur", "Plesiosaur", "DeepWaters", 700},
        {"Mothman", "Mothman", "Hell", 80},
        {"Bunyip", "Bunyip", "Hell", 250},
        {"GargoyleBat", "Gargoyle Bat", "Hell", 60},
        {"WingedImp", "Winged Imp", "Hell", 25},
        {"Manticore", "Manticore", "Hell", 300},
        {"Chupacabra", "Chupacabra", "Hell", 30},
        {"Dullahan", "Dullahan", "Hell", 650},
        {"Cerberus", "Cerberus", "Hell", 200},
        {"TripleCobra", "Triple Cobra", "AncientRuins", 25},
        {"Leviathan", "Leviathan", "AncientRuins", 80000},
        {"Microraptor", "Microraptor", "AncientRuins", 1},
        {"Archaeopteryx", "Archaeopteryx", "AncientRuins", 0.8},
        {"Qilin", "Qilin", "AncientRuins", 350},
        {"Sphinx", "Sphinx", "AncientRuins", 400},
        {"Minotaur", "Minotaur", "AncientRuins", 350},
        {"Hydra", "Hydra", "AncientRuins", 6000},
        {"Raiju", "Raiju", "MythicalParadise", 20},
        {"Unicorn", "Unicorn", "MythicalParadise", 450},
        {"Pegasus", "Pegasus", "MythicalParadise", 500},
        {"Simurgh", "Simurgh", "MythicalParadise", 900},
        {"Amphiptere", "Amphiptere", "MythicalParadise", 150},
        {"Wyvern", "Wyvern", "MythicalParadise", 1200},
        {"ClassicDragon", "Dragon", "MythicalParadise", 5000},
        {"FirePhoenix", "Phoenix", "MythicalParadise", 25},
        {"BlackCat", "Black Cat", "ShadowRealm", 4.5},
        {"CursedRaven", "Cursed Raven", "ShadowRealm", 1.5},
        {"CursedOwl", "Cursed Owl", "ShadowRealm", 2.5},
        {"ShadowWolf", "Shadow Wolf", "ShadowRealm", 70},
        {"PhantomDog", "Phantom Dog", "ShadowRealm", 35},
        {"Hellhound", "Hellhound", "ShadowRealm", 350},
        {"ShadowDemon", "Shadow Demon", "ShadowRealm", 300},
        {"Nightmare", "Nightmare", "ShadowRealm", 700},
        {"RavenHalloween", "Raven", "HarvestFields", 1.5},
        {"ZombieCrow", "Zombie Crow", "HarvestFields", 1.2},
        {"Scarecrow", "Scarecrow", "HarvestFields", 25},
        {"WitchFamiliarCat", "Witch\'s Cat", "HarvestFields", 4.5},
        {"JackOLantern", "Jack-o\'-Lantern", "HarvestFields", 60},
        {"Witch", "Witch", "HarvestFields", 60},
        {"Golem", "Pumpkin Golem", "HarvestFields", 900},
        {"Horseman", "Headless Horseman", "HarvestFields", 650},
        {"Ghost", "Ghost", "PhantomHarbor", 0.5},
        {"Poltergeist", "Poltergeist", "PhantomHarbor", 0.8},
        {"Wraith", "Wraith", "PhantomHarbor", 1},
        {"Specter", "Specter", "PhantomHarbor", 1.2},
        {"Banshee", "Banshee", "PhantomHarbor", 2},
        {"GhostlyHorse", "Ghostly Horse", "PhantomHarbor", 300},
        {"Lich", "Lich", "PhantomHarbor", 80},
        {"GhostPirate", "Ghost Pirate", "PhantomHarbor", 90},
        {"ReactorHound", "Reactor Hound", "NuclearWasteland", 420},
        {"UraniumStag", "Uranium Stag", "NuclearWasteland", 650},
        {"BarrelBrute", "Barrel Brute", "NuclearWasteland", 1600},
        {"SludgeMimic", "Sludge Mimic", "NuclearWasteland", 900},
        {"ReactorGolem", "Reactor Golem", "NuclearWasteland", 8000},
        {"SirenSpire", "Siren Spire", "NuclearWasteland", 2500},
        {"GlassbackColossus", "Glassback Colossus", "NuclearWasteland", 12000},
        {"IsotopeAngel", "Isotope Angel", "NuclearWasteland", 300},
        {"FerroWyrm", "Ferro Wyrm", "NuclearWasteland", 5000},
        {"RadScarecrow", "Rad Scarecrow", "NuclearWasteland", 120},
        {"MeltdownIdol", "Meltdown Idol", "NuclearWasteland", 9000},
        {"WasteHarvester", "Waste Harvester", "NuclearWasteland", 3000},
        {"VampireBat", "Vampire Bat", "CursedCarnival", 40},
        {"HarlequinHyena", "Harlequin Hyena", "CursedCarnival", 90},
        {"SilverbackGorilla", "Silverback Gorilla", "CursedCarnival", 260},
        {"BlackPanther", "Black Panther", "CursedCarnival", 110},
        {"MarionetteMantis", "Marionette Mantis", "CursedCarnival", 180},
        {"IronhideRhino", "Ironhide Rhino", "CursedCarnival", 3200},
        {"PhantomTiger", "Phantom Tiger", "CursedCarnival", 280},
        {"SpectralMammoth", "Spectral Mammoth", "CursedCarnival", 7000},
        {"NightmareGriffin", "Nightmare Griffin", "CursedCarnival", 600},
        {"CircusChimera", "Circus Chimera", "CursedCarnival", 900},
        {"RingmasterRevenant", "Ringmaster Revenant", "CursedCarnival", 150},
        {"DreadmaneBehemoth", "Dreadmane Behemoth", "CursedCarnival", 14000},
        {"SunspotJerboa", "Sunspot Jerboa", "EclipseKingdom", 6},
        {"CrescentIbis", "Crescent Ibis", "EclipseKingdom", 14},
        {"LanternPangolin", "Lantern Pangolin", "EclipseKingdom", 120},
        {"CrownIbex", "Crown Ibex", "EclipseKingdom", 140},
        {"MoondialRam", "Moondial Ram", "EclipseKingdom", 320},
        {"OrreryCrane", "Orrery Crane", "EclipseKingdom", 40},
        {"VeilwingLynx", "Veilwing Lynx", "EclipseKingdom", 160},
        {"GildedHippocampus", "Gilded Hippocampus", "EclipseKingdom", 900},
        {"CoronaSalamander", "Corona Salamander", "EclipseKingdom", 260},
        {"RoyalLamassu", "Royal Lamassu", "EclipseKingdom", 4200},
        {"CrownbreakerAurochs", "Crownbreaker Aurochs", "EclipseKingdom", 6500},
        {"EclipseDragon", "Eclipse Dragon", "EclipseKingdom", 12000},
        {"StardustMarmot", "Stardust Marmot", "StarfallHeights", 8},
        {"MeteorArmadillo", "Meteor Armadillo", "StarfallHeights", 55},
        {"CometHare", "Comet Hare", "StarfallHeights", 9},
        {"NebulaAxolotl", "Nebula Axolotl", "StarfallHeights", 30},
        {"OrbitTortoise", "Orbit Tortoise", "StarfallHeights", 950},
        {"AuroraMoth", "Aurora Moth", "StarfallHeights", 20},
        {"ConstellationStag", "Constellation Stag", "StarfallHeights", 480},
        {"GravityManta", "Gravity Manta", "StarfallHeights", 2600},
        {"QuasarJaguar", "Quasar Jaguar", "StarfallHeights", 340},
        {"StarforgedGriffin", "Starforged Griffin", "StarfallHeights", 1900},
        {"SupernovaLion", "Supernova Lion", "StarfallHeights", 2500},
        {"GalaxyLeviathan", "Galaxy Leviathan", "StarfallHeights", 60000},
        {"IronhornRam", "Ironhorn Ram", "TitanPeaks", 180},
        {"BoulderbackYak", "Boulderback Yak", "TitanPeaks", 1400},
        {"StormhideBison", "Stormhide Bison", "TitanPeaks", 1600},
        {"MagmaclawBear", "Magmaclaw Bear", "TitanPeaks", 950},
        {"ThunderwingRoc", "Thunderwing Roc", "TitanPeaks", 1800},
        {"EarthshakerMammoth", "Earthshaker Mammoth", "TitanPeaks", 9000},
        {"WarlordGorilla", "Warlord Gorilla", "TitanPeaks", 450},
        {"StormlordKirin", "Stormlord Kirin", "TitanPeaks", 700},
        {"ObsidianBasilisk", "Obsidian Basilisk", "TitanPeaks", 3500},
        {"SkybreakerGaruda", "Skybreaker Garuda", "TitanPeaks", 1500},
        {"WorldeaterHydra", "Worldeater Hydra", "TitanPeaks", 30000},
        {"WorldbreakerKaiju", "Worldbreaker Kaiju", "TitanPeaks", 90000},
        {"BoltFerret", "Bolt Ferret", "MechaMetropolis", 120},
        {"GearshellTurtle", "Gearshell Turtle", "MechaMetropolis", 2200},
        {"TurboCheetah", "Turbo Cheetah", "MechaMetropolis", 650},
        {"LaserLynx", "Laser Lynx", "MechaMetropolis", 480},
        {"SteelhornRhino", "Steelhorn Rhino", "MechaMetropolis", 6500},
        {"HoverShark", "Hover Shark", "MechaMetropolis", 3200},
        {"RocketEagle", "Rocket Eagle", "MechaMetropolis", 900},
        {"PlasmaPanther", "Plasma Panther", "MechaMetropolis", 1100},
        {"CyberRex", "Cyber Rex", "MechaMetropolis", 18000},
        {"RailgunScorpion", "Railgun Scorpion", "MechaMetropolis", 7500},
        {"MechaPhoenix", "Mecha Phoenix", "MechaMetropolis", 2500},
        {"MechaDragon", "Mecha Dragon", "MechaMetropolis", 60000},
        {"LullabyBadger", "Lullaby Badger", "Dreamland", 0},
        {"MoonbeamWolf", "Moonbeam Wolf", "Dreamland", 0},
        {"SlumberBear", "Slumber Bear", "Dreamland", 0},
        {"MistveilKitsune", "Mistveil Kitsune", "Dreamland", 0},
        {"GlowdreamAnglerfish", "Glowdream Anglerfish", "Dreamland", 0},
        {"CloudWhale", "Cloud Whale", "Dreamland", 0},
        {"StarfinMegalodon", "Starfin Megalodon", "Dreamland", 0},
        {"NebulaKraken", "Nebula Kraken", "Dreamland", 0},
        {"SugarcloudUnicorn", "Sugarcloud Unicorn", "Dreamland", 0},
        {"DaydreamPegasus", "Daydream Pegasus", "Dreamland", 0},
        {"LullabyWyvern", "Lullaby Wyvern", "Dreamland", 0},
        {"AuroraPhoenix", "Aurora Phoenix", "Dreamland", 0},
        {"SleepwalkerGhost", "Sleepwalker Ghost", "Dreamland", 0},
        {"MoonlitSpecter", "Moonlit Specter", "Dreamland", 0},
        {"MistmaneSteed", "Mistmane Steed", "Dreamland", 0},
        {"DreamsailPirate", "Dreamsail Pirate", "Dreamland", 0},
        {"DozingJerboa", "Dozing Jerboa", "Dreamland", 0},
        {"NightlightPangolin", "Nightlight Pangolin", "Dreamland", 0},
        {"WoolgatherRam", "Woolgather Ram", "Dreamland", 0},
        {"StarveilLynx", "Starveil Lynx", "Dreamland", 0},
        {"CloudtideHippocampus", "Cloudtide Hippocampus", "Dreamland", 0},
        {"NightcandleSalamander", "Nightcandle Salamander", "Dreamland", 0},
        {"SlumberingLamassu", "Slumbering Lamassu", "Dreamland", 0},
        {"DreamhornAurochs", "Dreamhorn Aurochs", "Dreamland", 0},
        {"DreamDragon", "Dream Dragon", "Dreamland", 0},
        {"CaramelAppleFox", "Caramel Apple Fox", "Thanksgiving", 0},
        {"CranberryCrumbleCrab", "Cranberry Crumble Crab", "Thanksgiving", 0},
        {"MapleMoose", "Maple Moose", "Thanksgiving", 0},
        {"FrostberryOwl", "Frostberry Owl", "Thanksgiving", 0},
        {"CranberryCardinal", "Cranberry Cardinal", "Thanksgiving", 0},
        {"SageMammoth", "Sage Mammoth", "Thanksgiving", 0},
        {"ChowderOtter", "Chowder Otter", "Thanksgiving", 0},
        {"FalloutFirebird", "Fallout Firebird", "Thanksgiving", 0},
        {"StuffingHedgehog", "Stuffing Hedgehog", "Thanksgiving", 0},
        {"ParadePeacock", "Parade Peacock", "Thanksgiving", 0},
        {"CiderSpecter", "Cider Specter", "Thanksgiving", 0},
        {"CornucopiaStag", "Cornucopia Stag", "Thanksgiving", 0},
        {"GravyBoatGull", "Gravy Boat Gull", "Thanksgiving", 0},
        {"ReactorRaccoon", "Reactor Raccoon", "Thanksgiving", 0},
        {"MutantPumpkinRhino", "Mutant Pumpkin Rhino", "Thanksgiving", 0},
        {"BigTopBadger", "Big Top Badger", "Thanksgiving", 0},
        {"CandyAppleLion", "Candy Apple Lion", "Thanksgiving", 0},
        {"CrownedPheasant", "Crowned Pheasant", "Thanksgiving", 0},
        {"CrescentPieWyvern", "Crescent Pie Wyvern", "Thanksgiving", 0},
        {"PlatterTurkey", "Platter Turkey", "Thanksgiving", 0},
        {"CosmicCranberryWhale", "Cosmic Cranberry Whale", "Thanksgiving", 0},
        {"GrandGobbler", "Grand Gobbler", "Thanksgiving", 0},
        {"FrostedSeaOtter", "Frosted Sea Otter", "DeepFreeze", 0},
        {"FrostfinDolphin", "Frostfin Dolphin", "DeepFreeze", 0},
        {"SnowcapIbex", "Snowcap Ibex", "DeepFreeze", 0},
        {"AvalancheYak", "Avalanche Yak", "DeepFreeze", 0},
        {"IcicleLynx", "Icicle Lynx", "DeepFreeze", 0},
        {"SnowpineMoose", "Snowpine Moose", "DeepFreeze", 0},
        {"GlacierWalrus", "Glacier Walrus", "DeepFreeze", 0},
        {"BlizzardPolarBear", "Blizzard Polar Bear", "DeepFreeze", 0},
        {"PermafrostSabertooth", "Permafrost Sabertooth", "DeepFreeze", 0},
        {"GlacierMammoth", "Glacier Mammoth", "DeepFreeze", 0},
        {"IcebergNarwhal", "Iceberg Narwhal", "DeepFreeze", 0},
        {"IcefangShark", "Icefang Shark", "DeepFreeze", 0},
        {"FrostfireSalamander", "Frostfire Salamander", "DeepFreeze", 0},
        {"FrozenHellhound", "Frozen Hellhound", "DeepFreeze", 0},
        {"FrozenPharaohCat", "Frozen Pharaoh Cat", "DeepFreeze", 0},
        {"IceSphinx", "Ice Sphinx", "DeepFreeze", 0},
        {"FrostGriffin", "Frost Griffin", "DeepFreeze", 0},
        {"FrostwingPegasus", "Frostwing Pegasus", "DeepFreeze", 0},
        {"ShiverWraith", "Shiver Wraith", "DeepFreeze", 0},
        {"ChillshadeBat", "Chillshade Bat", "DeepFreeze", 0},
        {"BlizzardBanshee", "Blizzard Banshee", "DeepFreeze", 0},
        {"FrostbittenScarecrow", "Frostbitten Scarecrow", "DeepFreeze", 0},
        {"FrostfieldRabbit", "Frostfield Rabbit", "DeepFreeze", 0},
        {"SnowdriftOwl", "Snowdrift Owl", "DeepFreeze", 0},
        {"IceboundKraken", "Icebound Kraken", "DeepFreeze", 0},
        {"FrozenPirateParrot", "Frozen Pirate Parrot", "DeepFreeze", 0},
        {"GlacierLeviathan", "Glacier Leviathan", "DeepFreeze", 0},
        {"CryoRaccoon", "Cryo Raccoon", "DeepFreeze", 0},
        {"CoolantCrocodile", "Coolant Crocodile", "DeepFreeze", 0},
        {"FrozenReactorGolem", "Frozen Reactor Golem", "DeepFreeze", 0},
        {"SnowconeMonkey", "Snowcone Monkey", "DeepFreeze", 0},
        {"FrostyCarouselHorse", "Frosty Carousel Horse", "DeepFreeze", 0},
        {"IceRingmasterBear", "Ice Ringmaster Bear", "DeepFreeze", 0},
        {"FrostcrownFox", "Frostcrown Fox", "DeepFreeze", 0},
        {"GlacialKnightRam", "Glacial Knight Ram", "DeepFreeze", 0},
        {"FrozenThroneWyvern", "Frozen Throne Wyvern", "DeepFreeze", 0},
        {"CometIceHare", "Comet Ice Hare", "DeepFreeze", 0},
        {"FrozenNebulaMoth", "Frozen Nebula Moth", "DeepFreeze", 0},
        {"AuroraFrostFox", "Aurora Frost Fox", "DeepFreeze", 0},
        {"PolarCometBear", "Polar Comet Bear", "DeepFreeze", 0},
        {"GlacierStarWhale", "Glacier Star Whale", "DeepFreeze", 0},
        {"CrystalConstellationStag", "Crystal Constellation Stag", "DeepFreeze", 0},
        {"IceMonster", "Ice Monster", "DeepFreeze", 0},
        {"MittenMarmoset", "Mitten Marmoset", "SnowGlobe", 0},
        {"EarmuffSloth", "Earmuff Sloth", "SnowGlobe", 0},
        {"CocoaPuffin", "Cocoa Puffin", "SnowGlobe", 0},
        {"BeanieBeluga", "Beanie Beluga", "SnowGlobe", 0},
        {"WoollyAlpaca", "Woolly Alpaca", "SnowGlobe", 0},
        {"TobogganMuskOx", "Toboggan Musk Ox", "SnowGlobe", 0},
        {"FiresideErmine", "Fireside Ermine", "SnowGlobe", 0},
        {"FlurryElk", "Flurry Elk", "SnowGlobe", 0},
        {"MarshmallowChinchilla", "Marshmallow Chinchilla", "SnowGlobe", 0},
        {"SleetCaribou", "Sleet Caribou", "SnowGlobe", 0},
        {"TundraRhino", "Tundra Rhino", "SnowGlobe", 0},
        {"PowderStegosaurus", "Powder Stegosaurus", "SnowGlobe", 0},
        {"SwirlManatee", "Swirl Manatee", "SnowGlobe", 0},
        {"TwinkleOrca", "Twinkle Orca", "SnowGlobe", 0},
        {"EmberMongoose", "Ember Mongoose", "SnowGlobe", 0},
        {"HearthfireManticore", "Hearthfire Manticore", "SnowGlobe", 0},
        {"IglooTortoise", "Igloo Tortoise", "SnowGlobe", 0},
        {"NorthwindHippogriff", "Northwind Hippogriff", "SnowGlobe", 0},
        {"ShimmerFawn", "Shimmer Fawn", "SnowGlobe", 0},
        {"SilverpineDrake", "Silverpine Drake", "SnowGlobe", 0},
        {"MidnightMink", "Midnight Mink", "SnowGlobe", 0},
        {"WhiteoutPanther", "Whiteout Panther", "SnowGlobe", 0},
        {"PineconeSquirrel", "Pinecone Squirrel", "SnowGlobe", 0},
        {"TimberWolverine", "Timber Wolverine", "SnowGlobe", 0},
        {"FjordAlbatross", "Fjord Albatross", "SnowGlobe", 0},
        {"HailstoneSerpent", "Hailstone Serpent", "SnowGlobe", 0},
        {"PuffballPlatypus", "Puffball Platypus", "SnowGlobe", 0},
        {"VelvetOcelot", "Velvet Ocelot", "SnowGlobe", 0},
        {"BorealGargoyle", "Boreal Gargoyle", "SnowGlobe", 0},
        {"EverwinterGorgon", "Everwinter Gorgon", "SnowGlobe", 0},
        {"KnittedLemur", "Knitted Lemur", "SnowGlobe", 0},
        {"ParkaBobcat", "Parka Bobcat", "SnowGlobe", 0},
        {"EvergreenTreant", "Evergreen Treant", "SnowGlobe", 0},
        {"SilvermaneKelpie", "Silvermane Kelpie", "SnowGlobe", 0},
        {"CozyTapir", "Cozy Tapir", "SnowGlobe", 0},
        {"FuzzyPronghorn", "Fuzzy Pronghorn", "SnowGlobe", 0},
        {"DuskwingTengu", "Duskwing Tengu", "SnowGlobe", 0},
        {"MidwinterUnicorn", "Midwinter Unicorn", "SnowGlobe", 0},
        {"ScarfQuokka", "Scarf Quokka", "SnowGlobe", 0},
        {"SparklePuma", "Sparkle Puma", "SnowGlobe", 0},
        {"NorthlightWyrm", "Northlight Wyrm", "SnowGlobe", 0},
        {"GlimmerSasquatch", "Glimmer Sasquatch", "SnowGlobe", 0},
        {"FleeceHighlandCow", "Fleece Highland Cow", "SnowGlobe", 0},
        {"RidgebackBearcat", "Ridgeback Bearcat", "SnowGlobe", 0},
        {"WhitepeakWendigo", "Whitepeak Wendigo", "SnowGlobe", 0},
        {"SleetstormSleipnir", "Sleetstorm Sleipnir", "SnowGlobe", 0},
        {"OutlawKong", "Outlaw Kong", "SnowGlobe", 0},
        {"HollyHedgehog", "Holly Hedgehog", "ChristmasRaffle", 0},
        {"RibbonOtter", "Ribbon Otter", "ChristmasRaffle", 0},
        {"GarlandLlama", "Garland Llama", "ChristmasRaffle", 0},
        {"StockingHare", "Stocking Hare", "ChristmasRaffle", 0},
        {"PeppermintWalrus", "Peppermint Walrus", "ChristmasRaffle", 0},
        {"FruitcakeAnkylosaurus", "Fruitcake Ankylosaurus", "ChristmasRaffle", 0},
        {"BaublePufferfish", "Bauble Pufferfish", "ChristmasRaffle", 0},
        {"ChimneySalamander", "Chimney Salamander", "ChristmasRaffle", 0},
        {"JollyScarab", "Jolly Scarab", "ChristmasRaffle", 0},
        {"SugarplumQilin", "Sugarplum Qilin", "ChristmasRaffle", 0},
        {"CoalJackal", "Coal Jackal", "ChristmasRaffle", 0},
        {"NutmegBoar", "Nutmeg Boar", "ChristmasRaffle", 0},
        {"CarolSeahorse", "Carol Seahorse", "ChristmasRaffle", 0},
        {"FairyLightMoth", "Fairy Light Moth", "ChristmasRaffle", 0},
        {"LightstringSerpent", "Lightstring Serpent", "ChristmasRaffle", 0},
        {"WindUpMonkey", "Wind-Up Monkey", "ChristmasRaffle", 0},
        {"MusicBoxSwan", "Music Box Swan", "ChristmasRaffle", 0},
        {"TopstarLion", "Topstar Lion", "ChristmasRaffle", 0},
        {"CandlecrownGazelle", "Candlecrown Gazelle", "ChristmasRaffle", 0},
        {"SleighStallion", "Sleigh Stallion", "ChristmasRaffle", 0},
        {"WishingStarWolf", "Wishing Star Wolf", "ChristmasRaffle", 0},
        {"WorkshopGolem", "Workshop Golem", "ChristmasRaffle", 0},
        {"GiftSackMinotaur", "Gift Sack Minotaur", "ChristmasRaffle", 0},
        {"ClockworkReindeer", "Clockwork Reindeer", "ChristmasRaffle", 0},
        {"TinboltPolarBear", "Tinbolt Polar Bear", "ChristmasRaffle", 0},
        {"GreatYuleGoat", "Great Yule Goat", "ChristmasRaffle", 0},
        {"NutcrackerGrizzly", "Nutcracker Grizzly", "Shop", 0},
        {"SleighbellMoose", "Sleighbell Moose", "Shop", 0},
        {"LivingPumpkin", "Pumpkin Monster", "Shop", 0},
        {"GiantSquid", "Giant Squid", "Shop", 0},
        {"WoollyMammoth", "Woolly Mammoth", "Shop", 0},
        {"Skeleton", "Skeleton", "Shop", 0},
        {"SkeletonHorse", "Skeleton Horse", "Shop", 0},
        {"Demon", "Demon", "Shop", 0},
        {"ReaperSteed", "Reaper Steed", "Shop", 0},
        {"Reaper", "Reaper", "Shop", 0},
        {"FairyFox", "Fairy Fox", "Shop", 0},
        {"MushroomBear", "Mushroom Bear", "Shop", 0},
        {"MysticMandrake", "Mystic Mandrake", "Shop", 0},
        {"SpellboundOwl", "Spellbound Owl", "Shop", 0},
        {"JadeKirin", "Jade Kirin", "Shop", 0},
        {"ArcanePhoenix", "Arcane Phoenix", "Shop", 0},
        {"SnowflakePenguin", "Snowflake Penguin", "Shop", 0},
        {"CrystalSnowLeopard", "Crystal Snow Leopard", "Shop", 0},
        {"BlizzardYeti", "Blizzard Yeti", "Shop", 0},
        {"AuroraReindeer", "Aurora Reindeer", "Shop", 0},
        {"DiamondFrostWolf", "Diamond Frost Wolf", "Shop", 0},
        {"NorthernLightsDragon", "Northern Lights Dragon", "Shop", 0},
        {"CandyCaneCorgi", "Candy Cane Corgi", "Shop", 0},
        {"MistletoeFox", "Mistletoe Fox", "Shop", 0},
        {"TinselRaccoon", "Tinsel Raccoon", "Shop", 0},
        {"GumdropPanda", "Gumdrop Panda", "Shop", 0},
        {"OrnamentPeacock", "Ornament Peacock", "Shop", 0},
        {"Krampus", "Krampus", "Shop", 0},
    }
    local StaticWeight = {}
    for _, a in ipairs(ANIMALS) do
        if a[4] > 0 then StaticWeight[a[1]] = a[4] end
    end

    -- โหลดโค้ดเกมทีละโมดูลคนละเธรด ตัวไหนค้างก็ไม่ลากตัวอื่น (ใช้ตอนเสกเท่านั้น)
    local AnimalUtil, Templates, AnimLib, Mutations, Econ
    local function loadOne(folderName, modName, assign)
        task.spawn(function() assign(getMod(folderName, modName)) end)
    end
    local function loadMods()
        loadOne("Shared", "AnimalUtil",      function(m) AnimalUtil = m end)
        loadOne("Shared", "AnimalTemplates", function(m) Templates = m end)
        loadOne("Shared", "AnimationLibrary", function(m) AnimLib = m end)
        loadOne("Shared", "Mutations",       function(m) Mutations = m end)
        loadOne("Config", "AnimalEconomy",   function(m) Econ = m end)
    end
    loadMods()

    local Sel = { Model = nil, Display = nil, Kg = 100, Label = true }
    local Entries = {}   -- { Model = ตัวสัตว์, Tag = พาร์ทป้ายชื่อ, Bb = BillboardGui }

    ----------------------------------------------
    -- ตัวช่วยคำนวณ
    ----------------------------------------------
    local function baseWeight(model)
        if StaticWeight[model] then return StaticWeight[model] end
        if type(Econ) == "table" and type(Econ.List) == "table" then
            local e = Econ.List[model]
            if e and tonumber(e.Weight) then return tonumber(e.Weight) end
        end
        return 1
    end
    local function calcMult(model, kg)
        local m = (math.max(kg, 0.0001) / baseWeight(model)) ^ (1 / 3)
        return math.clamp(m, 0.05, 150)
    end
    local function trimNum(v)
        local s = string.format("%.3f", v):gsub("0+$", ""):gsub("%.$", "")
        return s
    end
    local function fmtKg(kg)
        if Mutations and Mutations.FormatWeight then
            local ok, s = pcall(Mutations.FormatWeight, kg)
            if ok and type(s) == "string" then return s end
        end
        return trimNum(kg) .. " kg"
    end

    ----------------------------------------------
    -- วางตัว: หาพื้น / หาสวนของเรา
    ----------------------------------------------
    local function groundAt(pos)
        local ignore = { Folder }
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then table.insert(ignore, plr.Character) end
        end
        for _, tag in ipairs({ "Animal", "PlotAnimal" }) do
            for _, inst in ipairs(CollectionService:GetTagged(tag)) do
                table.insert(ignore, inst)
            end
        end
        local nav = workspace:FindFirstChild("NewAnimalView")
        if nav then table.insert(ignore, nav) end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = ignore
        local r = workspace:Raycast(pos + Vector3.new(0, 60, 0), Vector3.new(0, -300, 0), params)
        return r and r.Position or nil
    end

    local function getPlot()
        local plots = workspace:FindFirstChild("Plots")
        local idx   = LocalPlayer:GetAttribute("PlotIndex")
        return plots and idx and plots:FindFirstChild(tostring(idx)) or nil
    end

    ----------------------------------------------
    -- UI: การ์ดซ้าย (เลือกสัตว์) / การ์ดขวา (ตั้งค่า + ปุ่มเสก)
    ----------------------------------------------
    local PickCard = card(T.Spawn, "Left", "เลือกสัตว์")
    local SetCard  = card(T.Spawn, "Right", "เสกตัว")

    local function smallLabel(cd, text, h, col, font)
        return new("TextLabel", {
            Text = text, Font = font or Enum.Font.Gotham, TextSize = 12,
            TextColor3 = col or C.SubText, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h),
            LayoutOrder = nextOrder(cd), Parent = cd.Frame,
        })
    end
    local function button(cd, text, onClick)
        local b = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.TabActive,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Text,
            AutoButtonColor = true, BorderSizePixel = 0,
            LayoutOrder = nextOrder(cd), Parent = cd.Frame,
        }, { corner(10), stroke(C.Line, 1) })
        connect(b.MouseButton1Click, onClick)
        return b
    end

    -- ช่องค้นหา
    local Search = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = TRACK, BorderSizePixel = 0,
        Text = "", PlaceholderText = "ค้นหาชื่อสัตว์...", PlaceholderColor3 = C.SubText,
        ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = nextOrder(PickCard), Parent = PickCard.Frame,
    }, { corner(8), new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })

    local LoadLabel = smallLabel(PickCard, "กำลังโหลดรายชื่อสัตว์...", 18)

    -- รายการสัตว์ (เลื่อนได้)
    local ListFrame = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 300), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        LayoutOrder = nextOrder(PickCard), Parent = PickCard.Frame,
    }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

    -- ฝั่งขวา: สัตว์ที่เลือก
    local SelLabel = new("TextLabel", {
        Text = "ยังไม่ได้เลือกสัตว์", Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = C.Text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20),
        LayoutOrder = nextOrder(SetCard), Parent = SetCard.Frame,
    })
    local PreviewLabel = smallLabel(SetCard, "", 30)
    local StatusLabel
    local kgBox, setSlider

    local function refreshStatus(txt)
        if StatusLabel then
            StatusLabel.Text = "สถานะ: " .. (txt or "พร้อม") .. "  |  เสกไว้ " .. #Entries .. " ตัว"
        end
    end
    local function updatePreview()
        if not Sel.Model then
            SelLabel.Text = "ยังไม่ได้เลือกสัตว์"
            PreviewLabel.Text = ""
            return
        end
        local mult = calcMult(Sel.Model, Sel.Kg)
        SelLabel.Text = "เลือก: " .. Sel.Display
        PreviewLabel.Text = ("น้ำหนักพื้นฐาน %s  |  ตั้ง %s  |  ขนาด x%s"):format(
            fmtKg(baseWeight(Sel.Model)), fmtKg(Sel.Kg), trimNum(mult))
    end

    local function setKg(v, fromSlider)
        v = math.clamp(v, 0.01, 10000000)
        Sel.Kg = v
        if kgBox then kgBox.Text = trimNum(v) end
        if setSlider and not fromSlider then setSlider(v, true) end
        updatePreview()
    end

    -- สร้างแถวสัตว์
    local Rows = {}
    local SEL_COL = Color3.fromRGB(62, 62, 62)
    local function selectItem(item)
        Sel.Model, Sel.Display = item.Model, item.Display
        for _, r in ipairs(Rows) do
            r.Btn.BackgroundTransparency = (r.Item == item) and 0 or 1
        end
        updatePreview()
        refreshStatus("เลือก " .. item.Display .. " แล้ว")
    end

    task.spawn(function()
        local okL, errL = pcall(function()
            for i, a in ipairs(ANIMALS) do
                local item = { Model = a[1], Display = a[2], Area = a[3] }
                local b = new("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SEL_COL, BackgroundTransparency = 1,
                    Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i, Parent = ListFrame,
                }, { corner(8) })
                new("TextLabel", {
                    Text = item.Display, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.Text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    BackgroundTransparency = 1, Size = UDim2.new(1, -78, 1, 0),
                    Position = UDim2.fromOffset(8, 0), Parent = b,
                })
                new("TextLabel", {
                    Text = (a[4] > 0) and fmtKg(a[4]) or "-", Font = Enum.Font.Gotham, TextSize = 11,
                    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Right,
                    BackgroundTransparency = 1, Size = UDim2.fromOffset(66, 30),
                    Position = UDim2.new(1, -72, 0, 0), Parent = b,
                })
                table.insert(Rows, { Btn = b, Item = item,
                    Key = string.lower(item.Display .. " " .. item.Model .. " " .. item.Area) })
                connect(b.MouseButton1Click, function() selectItem(item) end)
                if i % 40 == 0 then task.wait() end
            end
            LoadLabel.Text = "มีสัตว์ " .. #ANIMALS .. " ตัว (พิมพ์ชื่อหรือชื่อโซนเพื่อค้นหา)"
            updatePreview()
        end)
        if not okL then LoadLabel.Text = "สร้างรายการไม่สำเร็จ: " .. tostring(errL) end
    end)

    connect(Search:GetPropertyChangedSignal("Text"), function()
        local q = string.lower(Search.Text)
        for _, r in ipairs(Rows) do
            r.Btn.Visible = (q == "") or (string.find(r.Key, q, 1, true) ~= nil)
        end
    end)

    -- น้ำหนัก (กก.): สไลเดอร์ + ช่องพิมพ์เอง + ปุ่มลัด
    setSlider = slider(SetCard, "น้ำหนัก (กก.)", 1, 1000, Sel.Kg,
        function(v) return v .. " กก." end,
        function(v) setKg(v, true) end)

    local kgRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(SetCard), Parent = SetCard.Frame,
    })
    new("TextLabel", {
        Text = "พิมพ์กิโลเอง", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(0.5, 0, 1, 0), Parent = kgRow,
    })
    kgBox = new("TextBox", {
        Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromScale(0.5, 0),
        BackgroundColor3 = TRACK, BorderSizePixel = 0, Text = trimNum(Sel.Kg),
        ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = C.Text,
        PlaceholderText = "กก.", PlaceholderColor3 = C.SubText, Parent = kgRow,
    }, { corner(8) })
    connect(kgBox.FocusLost, function()
        local n = tonumber((kgBox.Text:gsub(",", "")))
        if n and n > 0 then
            setKg(n, false)
        else
            kgBox.Text = trimNum(Sel.Kg)
        end
    end)

    local quick = new("Frame", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(SetCard), Parent = SetCard.Frame,
    }, { new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }) })
    for i, q in ipairs({ { "10", 10 }, { "100", 100 }, { "1k", 1000 }, { "10k", 10000 }, { "100k", 100000 } }) do
        local qb = new("TextButton", {
            Size = UDim2.new(0.2, -4, 1, 0), BackgroundColor3 = TRACK, BorderSizePixel = 0,
            Text = q[1], Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Text,
            AutoButtonColor = true, LayoutOrder = i, Parent = quick,
        }, { corner(7) })
        connect(qb.MouseButton1Click, function() setKg(q[2], false) end)
    end

    toggle(SetCard, "แสดงชื่อ+กิโลเหนือตัว", true, function(v)
        Sel.Label = v
        for _, e in ipairs(Entries) do
            if e.Bb then e.Bb.Enabled = v end
        end
    end)

    ----------------------------------------------
    -- เสกตัว
    ----------------------------------------------
    local function makeLabel(model, name, kg)
        local cf, sz = model:GetBoundingBox()
        local tag = new("Part", {
            Name = "DragonSpawnTag", Anchored = true, CanCollide = false, CanQuery = false,
            CanTouch = false, Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2),
            Position = cf.Position + Vector3.new(0, sz.Y / 2 + 1.2, 0), Parent = Folder,
        })
        local bb = new("BillboardGui", {
            Size = UDim2.fromOffset(240, 52), Adornee = tag, AlwaysOnTop = false,
            LightInfluence = 0, MaxDistance = 300, Enabled = Sel.Label, Parent = tag,
        })
        local function line(text, y, h, size, col)
            local tl = new("TextLabel", {
                Text = text, Font = Enum.Font.GothamBold, TextSize = size, TextColor3 = col,
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h),
                Position = UDim2.fromOffset(0, y), Parent = bb,
            })
            new("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0), Parent = tl })
        end
        line(name, 0, 26, 20, Color3.new(1, 1, 1))
        line(fmtKg(kg), 26, 24, 18, Color3.fromRGB(255, 230, 50))
        return tag, bb
    end

    local function createModel(name)
        if AnimalUtil and AnimalUtil.Create then
            local ok, m = pcall(AnimalUtil.Create, name)
            if ok and m then return m, true end
        end
        -- วิธีสำรอง: คัดลอกโมเดลจาก ReplicatedStorage.Animals ตรง ๆ
        local af = ReplicatedStorage:FindFirstChild("Animals")
        local tpl = af and af:FindFirstChild(name)
        if not tpl and Templates and Templates.Get then
            local ok, t = pcall(Templates.Get, name)
            if ok then tpl = t end
        end
        if not tpl then return nil, false end
        local m = tpl:Clone()
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored = true
                d.CanCollide = false
                d.CanTouch = false
                d.CanQuery = false
            elseif d:IsA("Highlight") then
                d:Destroy()
            end
        end
        if not m.PrimaryPart then m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart", true) end
        m:SetAttribute("AnimalName", name)
        return m, false
    end

    local function doSpawn(mode)
        local name = Sel.Model
        if not name then refreshStatus("ยังไม่ได้เลือกสัตว์") return end
        local model, viaGame = createModel(name)
        if not model then refreshStatus("ไม่พบโมเดล " .. Sel.Display .. " ในเกม (ยังไม่ปลดล็อก/ไม่ได้โหลด)") return end

        -- ขนาดตามกิโลที่ตั้ง
        local kg   = Sel.Kg
        local mult = calcMult(name, kg)
        model:SetAttribute("DisplayName", Sel.Display)
        if mult > 1.0001 and Mutations and Mutations.ApplySize then
            pcall(Mutations.ApplySize, model, mult)
        else
            pcall(function()
                model:ScaleTo(model:GetScale() * mult)
                model:SetAttribute("SizeMult", mult)
                model:SetAttribute("VisualScale", (model:GetAttribute("VisualScale") or 1) * mult)
            end)
        end

        local _, size = model:GetBoundingBox()
        local half = math.max(size.X, size.Z) / 2
        local hum, root = getChar()
        local pos, look, fallbackY
        local usedMode = mode

        if mode == "garden" then
            local plot = getPlot()
            local center, ext, topY
            if plot and plot:IsA("BasePart") then
                center, ext = plot.Position, plot.Size
                topY = plot.Position.Y + plot.Size.Y / 2
            elseif plot and plot:IsA("Model") then
                center, ext = plot:GetPivot().Position, plot:GetExtentsSize()
                topY = center.Y
            end
            if center then
                local radius = math.max(10, math.min(ext.X, ext.Z) * 0.3)
                local a = math.random() * math.pi * 2
                local r = math.sqrt(math.random()) * radius
                pos = center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
                look = Vector3.new(math.cos(a + 1), 0, math.sin(a + 1))
                fallbackY = topY
            else
                usedMode = "front"   -- หาสวนไม่เจอ วางหน้าตัวเราแทน
            end
        end
        if usedMode == "front" then
            if not (root and hum) then
                pcall(function() model:Destroy() end)
                refreshStatus("ไม่พบตัวละคร")
                return
            end
            local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            fwd = (fwd.Magnitude < 0.01) and Vector3.new(0, 0, -1) or fwd.Unit
            pos = root.Position + fwd * (half + 5)
            look = -fwd
            fallbackY = root.Position.Y - (hum.HipHeight + root.Size.Y / 2)
        end

        local gp = groundAt(pos) or Vector3.new(pos.X, fallbackY, pos.Z)
        local okP = viaGame and AnimalUtil and AnimalUtil.PlaceOnGround
            and pcall(AnimalUtil.PlaceOnGround, model, gp, look, model:GetAttribute("Hover") or 0)
        if not okP then
            model:PivotTo(CFrame.lookAt(gp, gp + look))
            local cf2, sz2 = model:GetBoundingBox()
            local dy = gp.Y - (cf2.Position.Y - sz2.Y / 2) + (model:GetAttribute("Hover") or 0)
            model:PivotTo(model:GetPivot() + Vector3.new(0, dy, 0))
        end
        model.Parent = Folder

        local entry = { Model = model }
        entry.Tag, entry.Bb = makeLabel(model, Sel.Display, kg)
        table.insert(Entries, entry)

        -- ให้ตัวสัตว์ขยับท่ายืน (Idle) เหมือนในเกม
        task.spawn(function()
            if not AnimLib then return end
            local deadline = os.clock() + 5
            while model.Parent and os.clock() < deadline do
                local okF, an = pcall(AnimLib.FindAnimator, model)
                if model.PrimaryPart and okF and an then break end
                task.wait(0.1)
            end
            if not model.Parent then return end
            pcall(AnimLib.EnsureAnimalClips, name)
            if model.Parent then
                pcall(AnimLib.PlayAnimal, model, "Idle", { FadeTime = 0 })
            end
        end)

        local where = (usedMode == "garden") and "ในสวน" or "หน้าตัวเรา"
        refreshStatus(("เสก %s %s %s"):format(Sel.Display, fmtKg(kg), where) .. (viaGame and "" or " (วิธีสำรอง)"))
    end

    local function removeEntry(e)
        pcall(function() e.Model:Destroy() end)
        if e.Tag then pcall(function() e.Tag:Destroy() end) end
    end

    button(SetCard, "🌳  เสกลงสวนของเรา", function() doSpawn("garden") end)
    button(SetCard, "✨  เสกหน้าตัวเรา", function() doSpawn("front") end)
    button(SetCard, "ลบตัวล่าสุด", function()
        local e = table.remove(Entries)
        if e then removeEntry(e) end
        refreshStatus("ลบตัวล่าสุดแล้ว")
    end)
    button(SetCard, "ลบทั้งหมด", function()
        for _, e in ipairs(Entries) do removeEntry(e) end
        table.clear(Entries)
        refreshStatus("ลบทั้งหมดแล้ว")
    end)

    StatusLabel = new("TextLabel", {
        Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.SubText,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(SetCard), Parent = SetCard.Frame,
    })
    refreshStatus("เลือกสัตว์ก่อนนะ")
    smallLabel(SetCard,
        "ตัวที่เสกเห็นเฉพาะเรา คนอื่นไม่เห็น ไม่ใช่สัตว์จริงในเซฟ ไม่มีรายได้ และจะหายเมื่อออกเกม " ..
        "น้ำหนักคิดตามสูตรของเกม (พื้นฐาน x ขนาด³) ขนาดสูงสุด x150", 62)
    updatePreview()
  end)
  if not okBlock then
    warn("[DragonHub] เสกตัวผิดพลาด: " .. tostring(errBlock))
    local ec = card(T.Spawn, "Left", "เสกตัวผิดพลาด")
    new("TextLabel", {
        Text = tostring(errBlock), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 90), LayoutOrder = nextOrder(ec), Parent = ec.Frame,
    })
  end
end

--------------------------------------------------
-- เปิด/ปิด UI
--------------------------------------------------
local function setVisible(v) Main.Visible = v end
local function toggleUI() setVisible(not Main.Visible) end

connect(CloseBtn.MouseButton1Click, function() setVisible(false) end)
connect(MinBtn.MouseButton1Click,   function() setVisible(false) end)

connect(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightControl then toggleUI() end
end)

--------------------------------------------------
-- ลากหน้าต่าง (ระบบเดียว ไม่เด้ง)
--------------------------------------------------
do
    local dragging, dragInput, startPos, startMouse

    local function clampPos(x, y)
        local vp = ScreenGui.AbsoluteSize
        local sz = Main.AbsoluteSize
        x = math.clamp(x, sz.X / 2, math.max(sz.X / 2, vp.X - sz.X / 2))
        y = math.clamp(y, sz.Y / 2, math.max(sz.Y / 2, vp.Y - sz.Y / 2))
        return x, y
    end

    local function beginDrag(i)
        if dragging or UIPrefs.Locked then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging, dragInput = true, i
        local abs = Main.AbsolutePosition - ScreenGui.AbsolutePosition + Main.AbsoluteSize / 2
        startPos = abs
        startMouse = Vector2.new(i.Position.X, i.Position.Y)
    end

    connect(Header.InputBegan, beginDrag)
    connect(TitleArea.InputBegan, beginDrag)

    connect(UserInputService.InputChanged, function(i)
        if not dragging then return end
        if dragInput.UserInputType == Enum.UserInputType.Touch then
            if i ~= dragInput then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local d = Vector2.new(i.Position.X, i.Position.Y) - startMouse
        local x, y = clampPos(startPos.X + d.X, startPos.Y + d.Y)
        Main.Position = UDim2.fromOffset(x, y)
    end)

    connect(UserInputService.InputEnded, function(i)
        if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
        end
    end)
end

--------------------------------------------------
-- แตะ 3 นิ้ว "พร้อมกัน" 2 ครั้ง เพื่อเปิด/ปิด (มือถือ)
--------------------------------------------------
do
    local REQUIRED_FINGERS = 3
    local REQUIRED_TAPS    = 2
    local SIMUL_WINDOW     = 0.2   -- นิ้วทั้ง 3 ต้องแตะลงภายในเวลานี้
    local MAX_HOLD         = 0.5   -- นิ้วที่นับเป็น "แตะ" ต้องปล่อยภายในเวลานี้
    local TAP_GAP          = 1.0   -- เวลาสูงสุดระหว่างการแตะ 3 นิ้วรอบที่ 1 กับ 2

    -- นิ้วที่ค้างอยู่ (เช่น นิ้วที่เดินด้วยจอยสติ๊ก) จะไม่ถูกนับ เพราะไม่ใช่การ "แตะ"
    -- นับเฉพาะนิ้วที่แตะแล้วปล่อยเร็ว จึงแตะ 3 นิ้วระหว่างเดินได้
    local down = {}            -- [input] = เวลาที่แตะลง (นิ้วที่ยังไม่ปล่อย)
    local taps = {}            -- { start = เวลาที่แตะลง } ของนิ้วที่แตะเร็วและปล่อยแล้ว
    local tapCount, lastTap = 0, 0

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        down[input] = os.clock()
    end)

    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        local startT = down[input]
        down[input] = nil
        if not startT then return end

        local now = os.clock()
        if now - startT > MAX_HOLD then return end   -- ค้างนาน = นิ้วเดิน/ลาก ไม่ใช่การแตะ
        table.insert(taps, { start = startT })

        -- ทิ้งการแตะเก่า
        for i = #taps, 1, -1 do
            if now - taps[i].start > 2 then table.remove(taps, i) end
        end

        -- ยังมีนิ้วที่เพิ่งแตะลงพร้อมกันและยังไม่ปล่อย -> รอให้ปล่อยครบก่อนค่อยนับ
        for _, t in pairs(down) do
            if math.abs(t - startT) <= SIMUL_WINDOW then return end
        end

        -- รวมนิ้วที่แตะลงพร้อมกัน (ภายใน SIMUL_WINDOW)
        local group = {}
        for i, tp in ipairs(taps) do
            if math.abs(tp.start - startT) <= SIMUL_WINDOW then table.insert(group, i) end
        end
        for k = #group, 1, -1 do table.remove(taps, group[k]) end

        if #group ~= REQUIRED_FINGERS then
            tapCount = 0
            return
        end

        if now - lastTap > TAP_GAP then tapCount = 0 end
        lastTap = now
        tapCount += 1
        if tapCount >= REQUIRED_TAPS then
            tapCount = 0
            toggleUI()
        end
    end)
end

--------------------------------------------------
-- เก็บกวาดเมื่อรันซ้ำ
--------------------------------------------------
local function cleanup()
    pcall(setAntiFling, false)
    AutoThrow.Alive = false
    pcall(setAutoThrow, false)
    AutoTrain.Alive = false
    pcall(setAutoTrain, false)
    pcall(setAutoX2, false)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() ScreenGui:Destroy() end)
    pcall(function() CursorGui:Destroy() end)
    UserInputService.MouseIconEnabled = true
end
if getgenv then getgenv().DragonHubCleanup = cleanup end

-- ไว้ใช้ตอนเพิ่มฟังก์ชันทีหลัง: T.<ชื่อ>.Left / T.<ชื่อ>.Right คือคอลัมน์ซ้าย/ขวาของแต่ละแท็บ
return T
