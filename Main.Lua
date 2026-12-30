
--[[
    JS LIKE BETA // SAFE POINTS
    PREMIUM DARK GAMING EDITION V3
    Compact UI / Smooth Auto Scroll
]]

-- SERVICIOS
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

-- VARIABLES PRINCIPALES
local LocalPlayer = Players.LocalPlayer
local PlaceId = game.PlaceId
local FileName = "TpSettings_" .. tostring(PlaceId) .. ".json"

local savedPositions = {}
local orderedNames = {}
local dropdownActive = false
local dropdownButtons = {}
local activeDraggingBtn = nil

-- COLORES
local COLOR_BG = Color3.fromRGB(12, 12, 14)
local COLOR_PANEL = Color3.fromRGB(20, 20, 23)
local COLOR_BUTTON = Color3.fromRGB(27, 27, 31)
local COLOR_BUTTON_HOVER = Color3.fromRGB(42, 30, 34)
local COLOR_ACCENT = Color3.fromRGB(230, 0, 35)
local COLOR_ACCENT_DARK = Color3.fromRGB(110, 0, 20)
local COLOR_TEXT = Color3.fromRGB(255, 255, 255)
local COLOR_MUTED = Color3.fromRGB(145, 145, 150)
local COLOR_LINE = Color3.fromRGB(48, 35, 39)

---------------------------------------------------------
-- FUNCIONES VISUALES
---------------------------------------------------------

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
    return corner
end

local function addStroke(object, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.Transparency = transparency or 0
    stroke.Parent = object
    return stroke
end

local function createTween(object, duration, properties)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

---------------------------------------------------------
-- GUARDADO
---------------------------------------------------------

local function saveToStorage()
    local dataToSave = {
        order = orderedNames,
        positions = {}
    }

    for name, cframe in pairs(savedPositions) do
        dataToSave.positions[name] = {cframe:GetComponents()}
    end

    if writefile then
        writefile(FileName, HttpService:JSONEncode(dataToSave))
    end
end

local function loadFromStorage()
    if readfile and isfile and isfile(FileName) then
        local success, decodedData = pcall(function()
            return HttpService:JSONDecode(readfile(FileName))
        end)

        if success and decodedData then
            if decodedData.order and decodedData.positions then
                for name, components in pairs(decodedData.positions) do
                    savedPositions[name] = CFrame.new(unpack(components))
                end

                orderedNames = decodedData.order
            else
                for name, components in pairs(decodedData) do
                    savedPositions[name] = CFrame.new(unpack(components))
                    table.insert(orderedNames, name)
                end
            end
        end
    end
end

loadFromStorage()

---------------------------------------------------------
-- INTERFAZ
---------------------------------------------------------

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TpMenuGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 20
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

---------------------------------------------------------
-- MENÚ PRINCIPAL
---------------------------------------------------------

local menuFrame = Instance.new("Frame")
menuFrame.Name = "TpMenuFrame"
menuFrame.Size = UDim2.new(0, 220, 0, 270)
menuFrame.Position = UDim2.new(0.5, -110, 0.4, 0)
menuFrame.BackgroundColor3 = COLOR_BG
menuFrame.BackgroundTransparency = 0.02
menuFrame.BorderSizePixel = 0
menuFrame.Active = true
menuFrame.Visible = false
menuFrame.Parent = screenGui

-- ESCALA UNIFORME DEL DISEÑO
local menuScale = Instance.new("UIScale")
menuScale.Scale = 0.88
menuScale.Parent = menuFrame

addCorner(menuFrame, 15)
addStroke(menuFrame, COLOR_ACCENT, 1.7, 0.05)

---------------------------------------------------------
-- DETALLE SUPERIOR
---------------------------------------------------------

local topLine = Instance.new("Frame")
topLine.Size = UDim2.new(0.35, 0, 0, 3)
topLine.Position = UDim2.new(0.325, 0, 0, 0)
topLine.BackgroundColor3 = COLOR_ACCENT
topLine.BorderSizePixel = 0
topLine.Parent = menuFrame

addCorner(topLine, 5)

---------------------------------------------------------
-- CABECERA
---------------------------------------------------------

local header = Instance.new("Frame")
header.Size = UDim2.new(1, -20, 0, 43)
header.Position = UDim2.new(0, 10, 0, 5)
header.BackgroundTransparency = 1
header.Active = true
header.Parent = menuFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -35, 0, 22)
title.Position = UDim2.new(0, 2, 0, 1)
title.BackgroundTransparency = 1
title.Text = "JS LIKE BETA"
title.TextColor3 = COLOR_TEXT
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -35, 0, 14)
subtitle.Position = UDim2.new(0, 3, 0, 23)
subtitle.BackgroundTransparency = 1
subtitle.Text = "SAFE POINTS  /  TELEPORT SYSTEM"
subtitle.TextColor3 = COLOR_MUTED
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 8
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 27, 0, 27)
closeButton.Position = UDim2.new(1, -27, 0, 4)
closeButton.BackgroundColor3 = COLOR_BUTTON
closeButton.Text = "×"
closeButton.TextColor3 = COLOR_MUTED
closeButton.TextSize = 20
closeButton.Font = Enum.Font.GothamMedium
closeButton.AutoButtonColor = false
closeButton.Parent = header

addCorner(closeButton, 8)

closeButton.MouseButton1Click:Connect(function()
    createTween(menuFrame, 0.15, {
        BackgroundTransparency = 0.5
    })

    task.wait(0.15)
    menuFrame.Visible = false
    menuFrame.BackgroundTransparency = 0.02
end)

local separator = Instance.new("Frame")
separator.Size = UDim2.new(1, -22, 0, 1)
separator.Position = UDim2.new(0, 11, 0, 51)
separator.BackgroundColor3 = COLOR_LINE
separator.BorderSizePixel = 0
separator.Parent = menuFrame

---------------------------------------------------------
-- BOLITA
---------------------------------------------------------

local toggleBolita = Instance.new("TextButton")
toggleBolita.Name = "ToggleBolita"
toggleBolita.Size = UDim2.new(0, 55, 0, 55)
toggleBolita.Position = UDim2.new(0.02, 0, 0.5, 0)
toggleBolita.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
toggleBolita.Text = "JsTp"
toggleBolita.TextColor3 = COLOR_ACCENT
toggleBolita.Font = Enum.Font.GothamBold
toggleBolita.TextSize = 13
toggleBolita.AutoButtonColor = false
toggleBolita.Parent = screenGui

addCorner(toggleBolita, 100)

local aspectRatio = Instance.new("UIAspectRatioConstraint")
aspectRatio.AspectRatio = 1
aspectRatio.Parent = toggleBolita

local strokeBolita = addStroke(toggleBolita, COLOR_ACCENT, 1.5)
strokeBolita.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

---------------------------------------------------------
-- ARRASTRE SEGURO BOLITA
---------------------------------------------------------

local tbDragging = false
local tbDragStart
local tbStartPos
local tbActiveInput
local tbMoved = false

toggleBolita.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        if tbDragging then return end

        tbDragging = true
        tbDragStart = input.Position
        tbStartPos = toggleBolita.Position
        tbActiveInput = input
        tbMoved = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not tbDragging then return end

    local validInput = false

    if tbActiveInput.UserInputType == Enum.UserInputType.Touch then
        validInput = input == tbActiveInput
    else
        validInput = input.UserInputType == Enum.UserInputType.MouseMovement
    end

    if validInput then
        local delta = input.Position - tbDragStart

        if delta.Magnitude > 6 then
            tbMoved = true
        end

        toggleBolita.Position = UDim2.new(
            tbStartPos.X.Scale,
            tbStartPos.X.Offset + delta.X,
            tbStartPos.Y.Scale,
            tbStartPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if not tbDragging or input ~= tbActiveInput then return end

    tbDragging = false
    tbActiveInput = nil

    if not tbMoved then
        menuFrame.Visible = not menuFrame.Visible
    end
end)

---------------------------------------------------------
-- ARRASTRE MENÚ
---------------------------------------------------------

local menuDragging = false
local menuDragStart
local menuStartPos
local menuActiveInput

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        if menuDragging then return end

        menuDragging = true
        menuDragStart = input.Position
        menuStartPos = menuFrame.Position
        menuActiveInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not menuDragging then return end

    local validInput = false

    if menuActiveInput.UserInputType == Enum.UserInputType.Touch then
        validInput = input == menuActiveInput
    else
        validInput = input.UserInputType == Enum.UserInputType.MouseMovement
    end

    if validInput then
        local delta = input.Position - menuDragStart

        menuFrame.Position = UDim2.new(
            menuStartPos.X.Scale,
            menuStartPos.X.Offset + delta.X,
            menuStartPos.Y.Scale,
            menuStartPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if menuDragging and input == menuActiveInput then
        menuDragging = false
        menuActiveInput = nil
    end
end)

---------------------------------------------------------
-- CAMPO DE NOMBRE
---------------------------------------------------------

local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(1, -22, 0, 34)
textBox.Position = UDim2.new(0, 11, 0, 61)
textBox.BackgroundColor3 = COLOR_PANEL
textBox.TextColor3 = COLOR_TEXT
textBox.PlaceholderText = "  Nombre del Safe Point..."
textBox.PlaceholderColor3 = COLOR_MUTED
textBox.Font = Enum.Font.Gotham
textBox.TextSize = 11
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.ClearTextOnFocus = false
textBox.Parent = menuFrame

addCorner(textBox, 8)
addStroke(textBox, COLOR_LINE, 1)

---------------------------------------------------------
-- BOTONES
---------------------------------------------------------

local function createStyledButton(pos, size, text, accent)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = COLOR_BUTTON
    btn.Text = text
    btn.TextColor3 = accent and COLOR_ACCENT or COLOR_TEXT
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.AutoButtonColor = false
    btn.Parent = menuFrame

    addCorner(btn, 8)

    local stroke = addStroke(btn, COLOR_LINE, 1)

    btn.MouseEnter:Connect(function()
        createTween(btn, 0.13, {
            BackgroundColor3 = COLOR_BUTTON_HOVER
        })

        createTween(stroke, 0.13, {
            Color = COLOR_ACCENT
        })
    end)

    btn.MouseLeave:Connect(function()
        createTween(btn, 0.13, {
            BackgroundColor3 = COLOR_BUTTON
        })

        createTween(stroke, 0.13, {
            Color = COLOR_LINE
        })
    end)

    return btn
end

local deleteButton = createStyledButton(
    UDim2.new(0, 11, 0, 105),
    UDim2.new(0.5, -16, 0, 35),
    "BORRAR",
    false
)

local dropdownMain = createStyledButton(
    UDim2.new(0.5, 5, 0, 105),
    UDim2.new(0.5, -16, 0, 35),
    "VER TPS  ›",
    true
)

local saveButton = createStyledButton(
    UDim2.new(0, 11, 0, 148),
    UDim2.new(0.5, -16, 0, 35),
    "GUARDAR",
    false
)

local tpButton = createStyledButton(
    UDim2.new(0.5, 5, 0, 148),
    UDim2.new(0.5, -16, 0, 35),
    "TEPEAR",
    true
)

local tweenTpButton = createStyledButton(
    UDim2.new(0, 11, 0, 191),
    UDim2.new(1, -22, 0, 35),
    "TWEEN TP  →",
    true
)

---------------------------------------------------------
-- SLIDER
---------------------------------------------------------

local tweenSpeed = 150
local minSpeed, maxSpeed = 10, 500
local sliderDragging = false
local sliderActiveInput = nil

local sliderContainer = Instance.new("Frame")
sliderContainer.Size = UDim2.new(1, -22, 0, 34)
sliderContainer.Position = UDim2.new(0, 11, 0, 231)
sliderContainer.BackgroundTransparency = 1
sliderContainer.Parent = menuFrame

local sliderText = Instance.new("TextLabel")
sliderText.Size = UDim2.new(1, 0, 0, 15)
sliderText.BackgroundTransparency = 1
sliderText.Text = "VELOCIDAD  /  " .. tostring(tweenSpeed)
sliderText.TextColor3 = COLOR_TEXT
sliderText.Font = Enum.Font.GothamBold
sliderText.TextSize = 10
sliderText.Parent = sliderContainer

local sliderLine = Instance.new("Frame")
sliderLine.Size = UDim2.new(1, -4, 0, 5)
sliderLine.Position = UDim2.new(0, 2, 0, 23)
sliderLine.BackgroundColor3 = COLOR_BUTTON
sliderLine.BorderSizePixel = 0
sliderLine.Parent = sliderContainer

addCorner(sliderLine, 10)

local startPercentage = (tweenSpeed - minSpeed) / (maxSpeed - minSpeed)

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(startPercentage, 0, 1, 0)
sliderFill.BackgroundColor3 = COLOR_ACCENT
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderLine

addCorner(sliderFill, 10)

local sliderBall = Instance.new("TextButton")
sliderBall.Size = UDim2.new(0, 14, 0, 14)
sliderBall.Position = UDim2.new(startPercentage, -7, 0, -4)
sliderBall.BackgroundColor3 = COLOR_ACCENT
sliderBall.Text = ""
sliderBall.AutoButtonColor = false
sliderBall.Parent = sliderLine

addCorner(sliderBall, 100)

local function updateSlider(inputPosition)
    local relativeX = math.clamp(
        inputPosition.X - sliderLine.AbsolutePosition.X,
        0,
        sliderLine.AbsoluteSize.X
    )

    local percentage = relativeX / sliderLine.AbsoluteSize.X

    sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
    sliderBall.Position = UDim2.new(percentage, -7, 0, -4)

    tweenSpeed = math.floor(
        minSpeed + (maxSpeed - minSpeed) * percentage
    )

    sliderText.Text = "VELOCIDAD  /  " .. tostring(tweenSpeed)
end

sliderBall.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        sliderDragging = true
        sliderActiveInput = input
    end
end)

sliderLine.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        sliderDragging = true
        sliderActiveInput = input
        updateSlider(input.Position)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not sliderDragging then return end

    local validInput = false

    if sliderActiveInput.UserInputType == Enum.UserInputType.Touch then
        validInput = input == sliderActiveInput
    else
        validInput = input.UserInputType == Enum.UserInputType.MouseMovement
    end

    if validInput then
        updateSlider(input.Position)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if sliderDragging and input == sliderActiveInput then
        sliderDragging = false
        sliderActiveInput = nil
    end
end)

---------------------------------------------------------
-- DROPDOWN
---------------------------------------------------------

local dropdownListFrame = Instance.new("ScrollingFrame")
dropdownListFrame.Name = "DropdownFrame"
dropdownListFrame.Size = UDim2.new(0, 0, 0, 270)
dropdownListFrame.Position = UDim2.new(1, 7, 0, 0)
dropdownListFrame.BackgroundColor3 = COLOR_BG
dropdownListFrame.Visible = false
dropdownListFrame.ScrollBarThickness = 2
dropdownListFrame.ScrollBarImageColor3 = COLOR_ACCENT
dropdownListFrame.BorderSizePixel = 0
dropdownListFrame.ClipsDescendants = true
dropdownListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
dropdownListFrame.Parent = menuFrame

addCorner(dropdownListFrame, 12)
addStroke(dropdownListFrame, COLOR_ACCENT, 1.5)

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 3)
listLayout.Parent = dropdownListFrame

local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 7)
listPadding.PaddingBottom = UDim.new(0, 7)
listPadding.PaddingLeft = UDim.new(0, 6)
listPadding.PaddingRight = UDim.new(0, 6)
listPadding.Parent = dropdownListFrame

---------------------------------------------------------
-- REORDENAMIENTO Y AUTO-SCROLL
---------------------------------------------------------

local function refreshDropdown()
    for _, btn in pairs(dropdownButtons) do
        btn:Destroy()
    end

    dropdownButtons = {}

    for index, posName in ipairs(orderedNames) do
        if not savedPositions[posName] then
            continue
        end

        local item = Instance.new("TextButton")
        item.Name = "TP_" .. posName
        item.Size = UDim2.new(1, 0, 0, 32)
        item.BackgroundColor3 = COLOR_BUTTON
        item.AutoButtonColor = false
        item.Text = "  " .. posName
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.TextColor3 = COLOR_TEXT
        item.Font = Enum.Font.GothamMedium
        item.TextSize = 11
        item.BorderSizePixel = 0
        item.LayoutOrder = index
        item.Parent = dropdownListFrame

        addCorner(item, 7)

        local dragIcon = Instance.new("TextButton")
        dragIcon.Size = UDim2.new(0, 26, 1, 0)
        dragIcon.Position = UDim2.new(1, -3, 0, 0)
        dragIcon.AnchorPoint = Vector2.new(1, 0)
        dragIcon.BackgroundTransparency = 1
        dragIcon.Text = "≡"
        dragIcon.TextColor3 = COLOR_MUTED
        dragIcon.TextSize = 17
        dragIcon.Font = Enum.Font.GothamBold
        dragIcon.ZIndex = 2
        dragIcon.Parent = item

        local connectionMove
        local connectionUp

        dragIcon.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            if activeDraggingBtn ~= nil then return end

            activeDraggingBtn = item

            dropdownListFrame.ScrollingEnabled = false

            local activeDragInput = input
            local pointerY = input.Position.Y
            local originalOrder = {}

            for _, v in ipairs(orderedNames) do
                table.insert(originalOrder, v)
            end

            local originalIndex = item.LayoutOrder

            item.BackgroundColor3 = COLOR_ACCENT_DARK
            dragIcon.TextColor3 = COLOR_TEXT

            -- CALCULAR POSICIÓN SEGÚN EL SCROLL ACTUAL
            local function updateDragOrder()
                if activeDraggingBtn ~= item then return end

                local relativeY =
                    pointerY
                    - dropdownListFrame.AbsolutePosition.Y
                    + dropdownListFrame.CanvasPosition.Y
                    - 7

                local newIndex = math.clamp(
                    math.floor(relativeY / 35) + 1,
                    1,
                    #originalOrder
                )

                local currentOrder = {}

                for _, v in ipairs(originalOrder) do
                    table.insert(currentOrder, v)
                end

                local name = currentOrder[originalIndex]

                table.remove(currentOrder, originalIndex)
                table.insert(currentOrder, newIndex, name)

                orderedNames = currentOrder

                for i, n in ipairs(orderedNames) do
                    local btn = dropdownButtons[n]

                    if btn then
                        btn.LayoutOrder = i
                    end
                end
            end

            -- MOVIMIENTO DEL DEDO / RATÓN
            connectionMove = UserInputService.InputChanged:Connect(function(moveInput)
                local validInput = false

                if activeDragInput.UserInputType == Enum.UserInputType.Touch then
                    validInput = moveInput == activeDragInput
                else
                    validInput =
                        moveInput.UserInputType == Enum.UserInputType.MouseMovement
                end

                if not validInput then return end

                pointerY = moveInput.Position.Y
                updateDragOrder()
            end)

            -- AUTO-SCROLL PROGRESIVO
            task.spawn(function()
                while activeDraggingBtn == item do
                    task.wait(0.03)

                    if activeDraggingBtn ~= item then
                        break
                    end

                    local top = dropdownListFrame.AbsolutePosition.Y
                    local height = dropdownListFrame.AbsoluteSize.Y
                    local bottom = top + height

                    local edgeDistance = 38
                    local scrollAmount = 0

                    -- DESPLAZAMIENTO HACIA ARRIBA
                    if pointerY < top + edgeDistance then
                        local intensity = math.clamp(
                            (top + edgeDistance - pointerY) / edgeDistance,
                            0,
                            1
                        )

                        scrollAmount = -2 - (intensity * 3)

                    -- DESPLAZAMIENTO HACIA ABAJO
                    elseif pointerY > bottom - edgeDistance then
                        local intensity = math.clamp(
                            (pointerY - (bottom - edgeDistance)) / edgeDistance,
                            0,
                            1
                        )

                        scrollAmount = 2 + (intensity * 3)
                    end

                    if scrollAmount ~= 0 then
                        local maximumScroll = math.max(
                            0,
                            dropdownListFrame.AbsoluteCanvasSize.Y
                            - dropdownListFrame.AbsoluteSize.Y
                        )

                        local newCanvasY = math.clamp(
                            dropdownListFrame.CanvasPosition.Y + scrollAmount,
                            0,
                            maximumScroll
                        )

                        dropdownListFrame.CanvasPosition =
                            Vector2.new(0, newCanvasY)

                        updateDragOrder()
                    end
                end
            end)

            -- FINALIZAR ARRASTRE
            connectionUp = UserInputService.InputEnded:Connect(function(upInput)
                if upInput ~= activeDragInput then return end

                if activeDraggingBtn == item then
                    item.BackgroundColor3 = COLOR_BUTTON
                    dragIcon.TextColor3 = COLOR_MUTED

                    dropdownListFrame.ScrollingEnabled = true
                    activeDraggingBtn = nil

                    if connectionMove then
                        connectionMove:Disconnect()
                    end

                    if connectionUp then
                        connectionUp:Disconnect()
                    end

                    saveToStorage()
                    refreshDropdown()
                end
            end)
        end)

        item.MouseEnter:Connect(function()
            if activeDraggingBtn == nil then
                createTween(item, 0.12, {
                    BackgroundColor3 = COLOR_BUTTON_HOVER
                })
            end
        end)

        item.MouseLeave:Connect(function()
            if activeDraggingBtn == nil then
                createTween(item, 0.12, {
                    BackgroundColor3 = COLOR_BUTTON
                })
            end
        end)

        item.MouseButton1Click:Connect(function()
            textBox.Text = posName
        end)

        dropdownButtons[posName] = item
    end

    dropdownListFrame.CanvasSize = UDim2.new(
        0,
        0,
        0,
        #orderedNames * 35 + 14
    )
end

---------------------------------------------------------
-- ABRIR / CERRAR DROPDOWN
---------------------------------------------------------

dropdownMain.MouseButton1Click:Connect(function()
    dropdownActive = not dropdownActive

    if dropdownActive then
        refreshDropdown()

        dropdownListFrame.Visible = true

        createTween(dropdownListFrame, 0.2, {
            Size = UDim2.new(0, 130, 0, 270)
        })

        dropdownMain.Text = "VER TPS  ‹"
    else
        createTween(dropdownListFrame, 0.18, {
            Size = UDim2.new(0, 0, 0, 270)
        })

        dropdownMain.Text = "VER TPS  ›"

        task.wait(0.18)

        dropdownListFrame.Visible = false
    end
end)

---------------------------------------------------------
-- GUARDAR SAFE POINT
---------------------------------------------------------

saveButton.MouseButton1Click:Connect(function()
    if textBox.Text ~= ""
    and LocalPlayer.Character
    and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then

        if not savedPositions[textBox.Text] then
            table.insert(orderedNames, textBox.Text)
        end

        savedPositions[textBox.Text] =
            LocalPlayer.Character.HumanoidRootPart.CFrame

        saveToStorage()

        textBox.Text = ""
        refreshDropdown()
    end
end)

---------------------------------------------------------
-- TELETRANSPORTE
---------------------------------------------------------

tpButton.MouseButton1Click:Connect(function()
    if savedPositions[textBox.Text]
    and LocalPlayer.Character
    and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then

        LocalPlayer.Character.HumanoidRootPart.CFrame =
            savedPositions[textBox.Text]
    end
end)

---------------------------------------------------------
-- BORRAR SAFE POINT
---------------------------------------------------------

deleteButton.MouseButton1Click:Connect(function()
    if savedPositions[textBox.Text] then
        savedPositions[textBox.Text] = nil

        for i, name in ipairs(orderedNames) do
            if name == textBox.Text then
                table.remove(orderedNames, i)
                break
            end
        end

        saveToStorage()
        refreshDropdown()

        textBox.Text = ""
    end
end)

---------------------------------------------------------
-- TWEEN TP
---------------------------------------------------------

local currentTween = nil
local isTweening = false

tweenTpButton.MouseButton1Click:Connect(function()
    if isTweening and currentTween then
        currentTween:Cancel()

        isTweening = false
        tweenTpButton.Text = "TWEEN TP  →"

        return
    end

    if savedPositions[textBox.Text]
    and LocalPlayer.Character
    and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then

        local hrp = LocalPlayer.Character.HumanoidRootPart
        local targetCFrame = savedPositions[textBox.Text]

        local distance = (hrp.Position - targetCFrame.Position).Magnitude
        local timeToTake = distance / tweenSpeed

        local tweenInfo = TweenInfo.new(
            timeToTake,
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.Out,
            0,
            false,
            0
        )

        currentTween = TweenService:Create(
            hrp,
            tweenInfo,
            {CFrame = targetCFrame}
        )

        currentTween:Play()

        isTweening = true
        tweenTpButton.Text = "DETENER  ■"

        currentTween.Completed:Connect(function(playbackState)
            if playbackState == Enum.PlaybackState.Completed then
                isTweening = false
                tweenTpButton.Text = "TWEEN TP  →"
            end
        end)
    end
end)

---------------------------------------------------------
-- FINALIZACIÓN
---------------------------------------------------------

print("JS LIKE BETA // SAFE POINTS V3")
print("Compact UI + Smooth Auto Scroll cargado.")

