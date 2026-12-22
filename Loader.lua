
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local lp = Players.LocalPlayer
local pid = game.PlaceId

local HUB_LOGO = "rbxassetid://75850663384500"
local GUI_NAME = "NhoiiiXHubSelector"

local BG = Color3.fromRGB(12, 14, 24)
local CARD = Color3.fromRGB(22, 27, 42)
local CYAN = Color3.fromRGB(0, 220, 255)
local PURPLE = Color3.fromRGB(135, 75, 255)

local GameList = {
    [80469437126309] = "https://vxezestudio.online/api/scripts/script_r0VeAauEuUxPg/stream/init",
    [13772394625] = "https://api.xhider.xyz/files/v4/loaders/b264cc179514f7b3b7115beddfa456d9.lua",
    [10260193230] = "https://vxezestudio.online/api/scripts/script_5daKaeLU3NWyw/stream/init",
    [2753915549] = "BLOX_FRUITS_SELECTOR", 
    [4442272183] = "BLOX_FRUITS_SELECTOR", 
    [7449423635] = "BLOX_FRUITS_SELECTOR", 
    [85211729168715] = "BLOX_FRUITS_SELECTOR",
    [79091703265657] = "BLOX_FRUITS_SELECTOR",
    [100117331123089] = "BLOX_FRUITS_SELECTOR",
}

local function create(class, props, parent)
    local obj = Instance.new(class)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function outline(obj, color, transparency)
    return create("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1
    }, obj)
end

local function tween(obj, duration, properties)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    t:Play()
    return t
end

local function destroyOld()
    local containers = {}

    pcall(function()
        if gethui then
            table.insert(containers, gethui())
        end
    end)

    pcall(function()
        table.insert(containers, game:GetService("CoreGui"))
    end)

    table.insert(containers, lp:WaitForChild("PlayerGui"))

    for _, container in ipairs(containers) do
        pcall(function()
            local old = container:FindFirstChild(GUI_NAME)
            if old then
                old:Destroy()
            end
        end)
    end
end

local function mount(gui)
    local ok = pcall(function()
        if gethui then
            gui.Parent = gethui()
        else
            gui.Parent = game:GetService("CoreGui")
        end
    end)

    if not ok or not gui.Parent then
        gui.Parent = lp:WaitForChild("PlayerGui")
    end
end

local function loadUrl(url)
    local ok, err = pcall(function()
        local source = game:HttpGet(url)
        local fn, compileErr = loadstring(source)

        assert(fn, compileErr or "Compile error")
        fn()
    end)

    if not ok then
        warn("[NhoiiiX] Load error:", err)
    end
end

local function showSelector(titleText, options, initialStatus)
    destroyOld()

    local gui = create("ScreenGui", {
        Name = GUI_NAME,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })

    mount(gui)

    -- Main
    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(350, 355),
        Position = UDim2.new(0.5, -175, 0.5, -177),
        BackgroundColor3 = BG,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 1
    }, gui)

    round(main, 16)
    outline(main, CYAN, 0.45)

    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 29, 48)),
            ColorSequenceKeypoint.new(1, BG)
        }),
        Rotation = 45
    }, main)

    -- Header
    local header = create("Frame", {
        Size = UDim2.new(1, 0, 0, 90),
        BackgroundTransparency = 1,
        Active = false,
        ZIndex = 2
    }, main)

    local logo = create("ImageLabel", {
        Size = UDim2.fromOffset(55, 55),
        Position = UDim2.fromOffset(15, 14),
        BackgroundColor3 = CARD,
        Image = HUB_LOGO,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 3
    }, header)

    round(logo, 12)
    outline(logo, CYAN, 0.3)

    local title = create("TextLabel", {
        Size = UDim2.new(1, -115, 0, 30),
        Position = UDim2.fromOffset(82, 17),
        BackgroundTransparency = 1,
        Text = "NhoiiiX Hub",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 21,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, header)

    create("UIGradient", {
        Color = ColorSequence.new(CYAN, PURPLE)
    }, title)

    create("TextLabel", {
        Size = UDim2.new(1, -110, 0, 20),
        Position = UDim2.fromOffset(83, 47),
        BackgroundTransparency = 1,
        Text = titleText or "Select your hub",
        TextColor3 = Color3.fromRGB(155, 165, 190),
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, header)

    -- Close
    local close = create("TextButton", {
        Size = UDim2.fromOffset(29, 29),
        Position = UDim2.new(1, -40, 0, 12),
        BackgroundColor3 = Color3.fromRGB(48, 30, 43),
        Text = "×",
        TextColor3 = Color3.fromRGB(255, 105, 130),
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Active = true,
        Selectable = true,
        ZIndex = 10
    }, header)

    round(close, 8)

    close.Activated:Connect(function()
        tween(main, 0.2, {
            Size = UDim2.fromOffset(0, 0)
        })

        task.wait(0.2)
        gui:Destroy()
    end)

    -- Separator
    create("Frame", {
        Size = UDim2.new(1, -30, 0, 1),
        Position = UDim2.fromOffset(15, 88),
        BackgroundColor3 = CYAN,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        ZIndex = 3
    }, main)

    -- Section
    create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 25),
        Position = UDim2.fromOffset(15, 96),
        BackgroundTransparency = 1,
        Text = "AVAILABLE HUBS",
        TextColor3 = CYAN,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, main)

    -- Scrolling list
    local list = create("ScrollingFrame", {
        Name = "HubList",
        Size = UDim2.new(1, -30, 0, 175),
        Position = UDim2.fromOffset(15, 124),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = CYAN,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingEnabled = true,
        Active = true,
        ZIndex = 3
    }, main)

    create("UIPadding", {
        PaddingBottom = UDim.new(0, 5),
        PaddingRight = UDim.new(0, 5)
    }, list)

    create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, list)

    -- Status
    local status = create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 25),
        Position = UDim2.new(0, 15, 1, -34),
        BackgroundTransparency = 1,
        Text = initialStatus or "● Select a hub to continue",
        TextColor3 = Color3.fromRGB(145, 160, 185),
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4
    }, main)

    local busy = false

    local function makeButton(option, index)
        local button = create("TextButton", {
            Name = "Hub_" .. index,
            Size = UDim2.new(1, -5, 0, 48),
            BackgroundColor3 = CARD,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Active = true,
            Selectable = true,
            LayoutOrder = index,
            ZIndex = 4
        }, list)

        round(button, 10)
        local border = outline(button, Color3.fromRGB(60, 80, 110), 0.4)

        create("TextLabel", {
            Size = UDim2.fromOffset(30, 30),
            Position = UDim2.fromOffset(10, 9),
            BackgroundColor3 = Color3.fromRGB(25, 60, 80),
            Text = string.format("%02d", index),
            TextColor3 = CYAN,
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            Active = false,
            ZIndex = 5
        }, button)

        create("TextLabel", {
            Size = UDim2.new(1, -85, 1, 0),
            Position = UDim2.fromOffset(50, 0),
            BackgroundTransparency = 1,
            Text = option.label,
            TextColor3 = Color3.fromRGB(235, 240, 255),
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Active = false,
            ZIndex = 5
        }, button)

        create("TextLabel", {
            Size = UDim2.fromOffset(25, 35),
            Position = UDim2.new(1, -33, 0.5, -17),
            BackgroundTransparency = 1,
            Text = "›",
            TextColor3 = CYAN,
            TextSize = 27,
            Font = Enum.Font.GothamBold,
            Active = false,
            ZIndex = 5
        }, button)

        button.MouseEnter:Connect(function()
            if not busy then
                tween(button, 0.15, {
                    BackgroundColor3 = Color3.fromRGB(30, 48, 68)
                })
                tween(border, 0.15, {
                    Color = CYAN,
                    Transparency = 0
                })
            end
        end)

        button.MouseLeave:Connect(function()
            tween(button, 0.15, {
                BackgroundColor3 = CARD
            })
            tween(border, 0.15, {
                Color = Color3.fromRGB(60, 80, 110),
                Transparency = 0.4
            })
        end)

        button.Activated:Connect(function()
            if busy then return end
            busy = true

            status.Text = "● Loading " .. option.label .. "..."
            status.TextColor3 = CYAN

            task.spawn(function()
                local ok, err = pcall(function()
                    local source = game:HttpGet(option.url)
                    local fn, compileErr = loadstring(source)
                    assert(fn, compileErr or "Compile error")

                    gui:Destroy()
                    fn()
                end)

                if not ok then
                    warn("[NhoiiiX] Load error:", err)

                    if gui.Parent then
                        busy = false
                        status.Text = "● Failed to load! Try again."
                        status.TextColor3 = Color3.fromRGB(255, 100, 120)
                    end
                end
            end)
        end)
    end

    for index, option in ipairs(options) do
        makeButton(option, index)
    end

    if #options == 0 then
        create("TextLabel", {
            Size = UDim2.new(1, -10, 0, 70),
            BackgroundTransparency = 1,
            Text = "Game not supported",
            TextColor3 = Color3.fromRGB(160, 165, 185),
            TextSize = 13,
            Font = Enum.Font.Gotham,
            ZIndex = 4
        }, list)
    end

    -- Drag: chỉ kéo bằng vùng header trống, không dùng InputChanged toàn cục
    local dragging = false
    local dragStart
    local startPosition
    local dragInput

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = main.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart

            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    -- Intro
    local originalSize = main.Size
    main.Size = UDim2.fromOffset(0, 0)

    tween(main, 0.4, {
        Size = originalSize
    })
end

-- Router
local url = GameList[pid]

print("[NhoiiiX] PlaceId:", pid)

if url == "BLOX_FRUITS_SELECTOR" then

    showSelector("Blox Fruits | Choose your hub", {
        {
            label = "Aimbot PVP",
            url = "https://vxezestudio.online/api/scripts/script_Pa7uy5Z0mpKdN/stream/init"
        },
        {
            label = "NhoiiiX - RedZ",
            url = "https://vxezestudio.online/api/scripts/script_KSNOqPAlOI2lc/stream/init"
        }
    })

elseif url then
    loadUrl(url)

else
    warn("[NhoiiiX] Unsupported PlaceId:", pid)

    showSelector(
        "Game not supported",
        {},
        "PlaceId: " .. tostring(pid)
    )
end
