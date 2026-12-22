
-- NhoiiiX Hub Selector
-- HubSelector.lua

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local GUI_NAME = "NhoiiiXHubSelector"

local LOGO = "rbxassetid://75850663384500"

local BG = Color3.fromRGB(15, 18, 30)
local CARD = Color3.fromRGB(27, 33, 50)
local CYAN = Color3.fromRGB(0, 220, 255)
local WHITE = Color3.fromRGB(245, 248, 255)

local function create(class, props, parent)
    local obj = Instance.new(class)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function showSelector(titleText, options)
    local playerGui = LP:WaitForChild("PlayerGui")

    local old = playerGui:FindFirstChild(GUI_NAME)
    if old then
        old:Destroy()
    end

    local gui = create("ScreenGui", {
        Name = GUI_NAME,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999
    }, playerGui)

    -- Main window
    local main = create("Frame", {
        Size = UDim2.fromOffset(310, 285),
        Position = UDim2.new(0.5, -155, 0.5, -142),
        BackgroundColor3 = BG,
        BorderSizePixel = 0,
        Active = true
    }, gui)

    corner(main, 15)

    create("UIStroke", {
        Color = CYAN,
        Transparency = 0.45,
        Thickness = 1
    }, main)

    -- Drag header
    local header = create("Frame", {
        Name = "DragHeader",
        Size = UDim2.new(1, -48, 0, 65),
        Position = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
        Active = true
    }, main)

    -- Logo
    create("ImageLabel", {
        Size = UDim2.fromOffset(48, 48),
        Position = UDim2.fromOffset(15, 12),
        BackgroundTransparency = 1,
        Image = LOGO,
        ScaleType = Enum.ScaleType.Fit
    }, header)

    -- Title
    create("TextLabel", {
        Size = UDim2.new(1, -100, 0, 26),
        Position = UDim2.fromOffset(73, 14),
        BackgroundTransparency = 1,
        Text = "NhoiiiX Hub",
        TextColor3 = CYAN,
        TextSize = 19,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, header)

    create("TextLabel", {
        Size = UDim2.new(1, -100, 0, 20),
        Position = UDim2.fromOffset(74, 39),
        BackgroundTransparency = 1,
        Text = titleText or "Select your hub",
        TextColor3 = Color3.fromRGB(155, 165, 185),
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, header)

    -- Drag logic
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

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

    header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart

            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    -- Close button
    local close = create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -40, 0, 12),
        BackgroundColor3 = CARD,
        Text = "×",
        TextColor3 = Color3.fromRGB(255, 100, 120),
        TextSize = 20,
        Font = Enum.Font.GothamBold
    }, main)

    corner(close, 7)

    close.Activated:Connect(function()
        gui:Destroy()
    end)

    -- Separator
    create("Frame", {
        Size = UDim2.new(1, -30, 0, 1),
        Position = UDim2.fromOffset(15, 70),
        BackgroundColor3 = CYAN,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0
    }, main)

    -- Hub list
    local list = create("ScrollingFrame", {
        Name = "HubList",
        Size = UDim2.new(1, -30, 0, 155),
        Position = UDim2.fromOffset(15, 83),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = CYAN,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0)
    }, main)

    create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, list)

    -- Status
    local status = create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 20),
        Position = UDim2.new(0, 15, 1, -27),
        BackgroundTransparency = 1,
        Text = "● Select a hub",
        TextColor3 = Color3.fromRGB(155, 165, 185),
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, main)

    local busy = false

    -- Hub buttons
    for index, option in ipairs(options or {}) do
        local button = create("TextButton", {
            Name = "Hub_" .. index,
            Size = UDim2.new(1, -5, 0, 45),
            BackgroundColor3 = CARD,
            BorderSizePixel = 0,
            Text = "",
            LayoutOrder = index,
            AutoButtonColor = false
        }, list)

        corner(button, 9)

        create("UIStroke", {
            Color = Color3.fromRGB(60, 85, 110),
            Transparency = 0.5,
            Thickness = 1
        }, button)

        create("TextLabel", {
            Size = UDim2.new(1, -45, 1, 0),
            Position = UDim2.fromOffset(13, 0),
            BackgroundTransparency = 1,
            Text = option.label or ("Hub " .. index),
            TextColor3 = WHITE,
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left
        }, button)

        create("TextLabel", {
            Size = UDim2.fromOffset(25, 40),
            Position = UDim2.new(1, -32, 0.5, -20),
            BackgroundTransparency = 1,
            Text = "›",
            TextColor3 = CYAN,
            TextSize = 25,
            Font = Enum.Font.GothamBold
        }, button)

        button.MouseEnter:Connect(function()
            if not busy then
                TweenService:Create(button, TweenInfo.new(0.15), {
                    BackgroundColor3 = Color3.fromRGB(35, 48, 68)
                }):Play()
            end
        end)

        button.MouseLeave:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.15), {
                BackgroundColor3 = CARD
            }):Play()
        end)

        button.Activated:Connect(function()
            if busy then return end

            if type(option.onSelect) ~= "function" then
                status.Text = "● Hub action is not configured"
                status.TextColor3 = Color3.fromRGB(255, 180, 100)
                return
            end

            busy = true
            status.Text = "● Loading " .. (option.label or "Hub") .. "..."
            status.TextColor3 = CYAN

            task.spawn(function()
                local ok, err = pcall(option.onSelect)

                busy = false

                if not gui.Parent then
                    return
                end

                if ok then
                    status.Text = "● Hub loaded"
                    status.TextColor3 = Color3.fromRGB(100, 255, 160)
                else
                    warn("[NhoiiiX] " .. tostring(err))

                    status.Text = "● Failed - Try again"
                    status.TextColor3 = Color3.fromRGB(255, 100, 120)
                end
            end)
        end)
    end

    -- Intro animation
    local originalSize = main.Size
    main.Size = UDim2.fromOffset(0, 0)

    TweenService:Create(
        main,
        TweenInfo.new(
            0.35,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        {Size = originalSize}
    ):Play()

    return gui
end

return showSelector
