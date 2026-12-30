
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
local activeDraggingBtn = nil -- Candado definitivo para evitar duplicación de arrastres y lag

-- COLORES (ESTILO OSCURO CON ACENTO ROJO)
local COLOR_BG = Color3.fromRGB(12, 12, 12)
local COLOR_ACCENT = Color3.fromRGB(230, 0, 0)
local COLOR_ACCENT_DARK = Color3.fromRGB(110, 0, 0) -- Rojo granate oscuro y elegante para el arrastre
local COLOR_BUTTON_DROP = Color3.fromRGB(18, 18, 18)
local COLOR_TEXT = Color3.fromRGB(255, 255, 255)

---------------------------------------------------------
-- FUNCIONES DE GUARDADO
---------------------------------------------------------
local function saveToStorage()
    local dataToSave = { order = orderedNames, positions = {} }
    for name, cframe in pairs(savedPositions) do
        dataToSave.positions[name] = {cframe:GetComponents()}
    end
    if writefile then writefile(FileName, HttpService:JSONEncode(dataToSave)) end
end

local function loadFromStorage()
    if readfile and isfile and isfile(FileName) then
        local success, decodedData = pcall(function() return HttpService:JSONDecode(readfile(FileName)) end)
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

-- INTERFAZ
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TpMenuGui"
screenGui.ResetOnSpawn = false 
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local menuFrame = Instance.new("Frame", screenGui)
menuFrame.Name = "TpMenuFrame"
menuFrame.Size = UDim2.new(0, 190, 0, 210) 
menuFrame.Position = UDim2.new(0.5, -95, 0.4, 0)
menuFrame.BackgroundColor3 = COLOR_BG
menuFrame.BackgroundTransparency = 0.05
menuFrame.Active = true
menuFrame.BorderSizePixel = 0
menuFrame.Visible = false 
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 12)
local menuStroke = Instance.new("UIStroke", menuFrame)
menuStroke.Color = COLOR_ACCENT
menuStroke.Thickness = 2

-- BOLITA ICONO "JsTp"
local toggleBolita = Instance.new("TextButton", screenGui)
toggleBolita.Name = "ToggleBolita"
toggleBolita.Size = UDim2.new(0, 55, 0, 55)
toggleBolita.Position = UDim2.new(0.02, 0, 0.5, 0)
toggleBolita.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
toggleBolita.Text = "JsTp"
toggleBolita.TextColor3 = COLOR_ACCENT 
toggleBolita.Font = Enum.Font.GothamBold
toggleBolita.TextSize = 13 
toggleBolita.AutoButtonColor = false
Instance.new("UICorner", toggleBolita).CornerRadius = UDim.new(1, 0)
local aspectRatio = Instance.new("UIAspectRatioConstraint", toggleBolita) 
aspectRatio.AspectRatio = 1

local strokeBolita = Instance.new("UIStroke", toggleBolita)
strokeBolita.Color = COLOR_ACCENT
strokeBolita.Thickness = 1.5 
strokeBolita.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- LÓGICA DE LA BOLITA
local tbDragging, tbDragStart, tbStartPos
local tickStart = 0
local activeTouch = nil

toggleBolita.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if tbDragging then return end

        tbDragging = true
        tbDragStart = input.Position
        tbStartPos = toggleBolita.Position
        tickStart = tick()

        if input.UserInputType == Enum.UserInputType.Touch then
            activeTouch = input
        else
            activeTouch = nil
        end
    end
end)

toggleBolita.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if input.UserInputType == Enum.UserInputType.Touch and input ~= activeTouch then return end

        tbDragging = false
        activeTouch = nil

        if tick() - tickStart < 0.2 then
            menuFrame.Visible = not menuFrame.Visible
        end
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if tbDragging then
        if activeTouch then
            if input ~= activeTouch then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - tbDragStart
            toggleBolita.Position = UDim2.new(tbStartPos.X.Scale, tbStartPos.X.Offset + delta.X, tbStartPos.Y.Scale, tbStartPos.Y.Offset + delta.Y)
        end
    end
end)

-- LÓGICA ARRASTRE MENU
local dragging, dragStart, startPos
local mouseHoveringSlider = false
local activeMenuTouch = nil

menuFrame.InputBegan:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not mouseHoveringSlider then
        if dragging then return end

        dragging = true
        dragStart = input.Position
        startPos = menuFrame.Position

        if input.UserInputType == Enum.UserInputType.Touch then
            activeMenuTouch = input
        else
            activeMenuTouch = nil
        end
    end
end)

menuFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if input.UserInputType == Enum.UserInputType.Touch and input ~= activeMenuTouch then return end

        dragging = false
        activeMenuTouch = nil
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging then
        if activeMenuTouch then
            if input ~= activeMenuTouch then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            menuFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

-- TÍTULO
local title = Instance.new("TextLabel", menuFrame)
title.Size = UDim2.new(1, -20, 0, 30)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Js Like Beta // TPs"
title.TextColor3 = COLOR_ACCENT
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left

-- FUNCIÓN CREAR BOTONES
local function createStyledButton(pos, size, text)
    local btn = Instance.new("TextButton", menuFrame)
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    btn.Text = text
    btn.TextColor3 = COLOR_TEXT
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = COLOR_ACCENT
    stroke.Thickness = 1
    return btn
end

-- TEXTBOX
local textBox = Instance.new("TextBox", menuFrame)
textBox.Size = UDim2.new(0, 75, 0, 40)
textBox.Position = UDim2.new(0, 12, 0, 28)
textBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
textBox.TextColor3 = COLOR_TEXT
textBox.PlaceholderText = "Nombre.."
textBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
textBox.Font = Enum.Font.Gotham
textBox.TextSize = 12
Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", textBox, {Color = COLOR_ACCENT, Thickness = 1})

-- BOTONES BASE
local deleteButton = createStyledButton(UDim2.new(0, 93, 0, 28), UDim2.new(0, 85, 0, 40), "Borrar")
local dropdownMain = createStyledButton(UDim2.new(0, 12, 0, 72), UDim2.new(0, 75, 0, 40), "Ver Tps ►")
local tpButton = createStyledButton(UDim2.new(0, 12, 0, 116), UDim2.new(0, 75, 0, 40), "Tepear")
local saveButton = createStyledButton(UDim2.new(0, 93, 0, 72), UDim2.new(0, 85, 0, 40), "Guardar")
local tweenTpButton = createStyledButton(UDim2.new(0, 93, 0, 116), UDim2.new(0, 85, 0, 40), "Tween Tp")

-- SLIDER VELOCIDAD
local tweenSpeed = 150 
local minSpeed, maxSpeed = 10, 500
local sliderDragging = false

local sliderContainer = Instance.new("Frame", menuFrame)
sliderContainer.Size = UDim2.new(0, 166, 0, 35)
sliderContainer.Position = UDim2.new(0, 12, 0, 162)
sliderContainer.BackgroundTransparency = 1 
sliderContainer.MouseEnter:Connect(function() mouseHoveringSlider = true end)
sliderContainer.MouseLeave:Connect(function() mouseHoveringSlider = false end)

local sliderText = Instance.new("TextLabel", sliderContainer)
sliderText.Size = UDim2.new(1, 0, 0, 15)
sliderText.Position = UDim2.new(0, 0, 0, 0)
sliderText.BackgroundTransparency = 1
sliderText.Text = "Velocidad: " .. tostring(tweenSpeed)
sliderText.TextColor3 = COLOR_TEXT
sliderText.Font = Enum.Font.GothamBold
sliderText.TextSize = 11

local sliderLine = Instance.new("Frame", sliderContainer)
sliderLine.Size = UDim2.new(1, 0, 0, 4)
sliderLine.Position = UDim2.new(0, 0, 0, 22)
sliderLine.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
sliderLine.BorderSizePixel = 0
Instance.new("UICorner", sliderLine).CornerRadius = UDim.new(1, 0)

local sliderFill = Instance.new("Frame", sliderLine)
local startPercentage = (tweenSpeed - minSpeed) / (maxSpeed - minSpeed)
sliderFill.Size = UDim2.new(startPercentage, 0, 1, 0)
sliderFill.BackgroundColor3 = COLOR_ACCENT
sliderFill.BorderSizePixel = 0
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

local sliderBall = Instance.new("TextButton", sliderContainer)
sliderBall.Size = UDim2.new(0, 14, 0, 14)
sliderBall.Position = UDim2.new(startPercentage, -7, 0, 17)
sliderBall.BackgroundColor3 = COLOR_ACCENT
sliderBall.Text = ""
sliderBall.AutoButtonColor = false
Instance.new("UICorner", sliderBall).CornerRadius = UDim.new(1, 0)

sliderBall.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliderDragging = true
        mouseHoveringSlider = true
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local relativeX = math.clamp(input.Position.X - sliderLine.AbsolutePosition.X, 0, sliderLine.AbsoluteSize.X)
        local percentage = relativeX / sliderLine.AbsoluteSize.X
        sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
        sliderBall.Position = UDim2.new(percentage, -7, 0, 17)
        tweenSpeed = math.floor(minSpeed + (maxSpeed - minSpeed) * percentage)
        sliderText.Text = "Velocidad: " .. tostring(tweenSpeed)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliderDragging = false
        mouseHoveringSlider = false
    end
end)

-- DROPDOWN
local dropdownListFrame = Instance.new("ScrollingFrame", menuFrame)
dropdownListFrame.Name = "DropdownFrame"
dropdownListFrame.Size = UDim2.new(0, 0, 0, 210) 
dropdownListFrame.Position = UDim2.new(1, 5, 0, 0)
dropdownListFrame.BackgroundColor3 = COLOR_BG
dropdownListFrame.Visible = false
dropdownListFrame.ScrollBarThickness = 2
dropdownListFrame.BorderSizePixel = 0
dropdownListFrame.ClipsDescendants = true
Instance.new("UICorner", dropdownListFrame).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", dropdownListFrame, {Color = COLOR_ACCENT, Thickness = 2})

local listLayout = Instance.new("UIListLayout", dropdownListFrame)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder 

local function refreshDropdown()
    for _, btn in pairs(dropdownButtons) do btn:Destroy() end
    dropdownButtons = {}

    for index, posName in ipairs(orderedNames) do
        if not savedPositions[posName] then continue end

        local item = Instance.new("TextButton")
        item.Name = "TP_" .. posName
        item.Size = UDim2.new(1, 0, 0, 28)
        item.BackgroundColor3 = COLOR_BUTTON_DROP
        item.AutoButtonColor = false
        item.Text = "  " .. posName 
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.TextColor3 = COLOR_TEXT
        item.Font = Enum.Font.Gotham
        item.TextSize = 12
        item.BorderSizePixel = 0
        item.LayoutOrder = index
        item.Parent = dropdownListFrame

        -- LAS 3 RAYITAS (HAMBURGUESA)
        local dragIcon = Instance.new("TextButton", item)
        dragIcon.Size = UDim2.new(0, 25, 1, 0)
        dragIcon.Position = UDim2.new(1, 0, 0, 0)
        dragIcon.AnchorPoint = Vector2.new(1, 0)
        dragIcon.BackgroundTransparency = 1
        dragIcon.Text = "≡"
        dragIcon.TextColor3 = Color3.fromRGB(150, 150, 150)
        dragIcon.TextSize = 16
        dragIcon.Font = Enum.Font.GothamBold
        dragIcon.ZIndex = 2

        -- LÓGICA DE REORDENAMIENTO RESISTENTE A BUG DE MÓVIL
        local connectionMove, connectionUp

        dragIcon.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                -- ¡CANDADO!: Si ya hay otro botón arrastrándose, ignoramos por completo entradas fantasmas
                if activeDraggingBtn ~= nil then return end
                activeDraggingBtn = item

                dropdownListFrame.ScrollingEnabled = false

                local originalIndex = item.LayoutOrder
                local originalY = input.Position.Y
                local originalOrder = {}
                for _, v in ipairs(orderedNames) do table.insert(originalOrder, v) end

                -- Cambia al rojo oscuro/granate que pediste únicamente para este botón seleccionado
                item.BackgroundColor3 = COLOR_ACCENT_DARK
                dragIcon.TextColor3 = COLOR_TEXT

                connectionMove = UserInputService.InputChanged:Connect(function(moveInput)
                    if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                        local deltaY = moveInput.Position.Y - originalY
                        local slotsMoved = math.floor((deltaY / 28) + 0.5)
                        local newIndex = math.clamp(originalIndex + slotsMoved, 1, #originalOrder)

                        local currentOrder = {}
                        for _, v in ipairs(originalOrder) do table.insert(currentOrder, v) end

                        local name = currentOrder[originalIndex]
                        table.remove(currentOrder, originalIndex)
                        table.insert(currentOrder, newIndex, name)

                        orderedNames = currentOrder

                        -- Reordenación directa ultra-optimizada O(N) sin lag por indexación directa
                        for i, n in ipairs(orderedNames) do
                            local btn = dropdownButtons[n]
                            if btn then 
                                btn.LayoutOrder = i
                            end
                        end
                    end
                end)

                connectionUp = UserInputService.InputEnded:Connect(function(upInput)
                    if upInput.UserInputType == Enum.UserInputType.MouseButton1 or upInput.UserInputType == Enum.UserInputType.Touch then
                        -- Solo limpia si el botón que terminó el toque es el que realmente se estaba arrastrando
                        if activeDraggingBtn == item then
                            item.BackgroundColor3 = COLOR_BUTTON_DROP
                            dragIcon.TextColor3 = Color3.fromRGB(150, 150, 150)

                            dropdownListFrame.ScrollingEnabled = true
                            activeDraggingBtn = nil -- Liberamos el candado global

                            if connectionMove then connectionMove:Disconnect() end
                            if connectionUp then connectionUp:Disconnect() end

                            saveToStorage() 
                        end
                    end
                end)
            end
        end)

        -- Eventos Hover (Se deshabilitan visualmente si hay un arrastre en progreso)
        item.MouseEnter:Connect(function() 
            if activeDraggingBtn == nil then item.BackgroundColor3 = Color3.fromRGB(30, 30, 30) end
        end)
        item.MouseLeave:Connect(function() 
            if activeDraggingBtn == nil then item.BackgroundColor3 = COLOR_BUTTON_DROP end
        end)
        item.MouseButton1Click:Connect(function() textBox.Text = posName end)

        dropdownButtons[posName] = item
    end
    dropdownListFrame.CanvasSize = UDim2.new(0, 0, 0, #orderedNames * 28)
end

dropdownMain.MouseButton1Click:Connect(function()
    dropdownActive = not dropdownActive
    if dropdownActive then 
        refreshDropdown()
        dropdownListFrame.Visible = true
        TweenService:Create(dropdownListFrame, TweenInfo.new(0.2), {Size = UDim2.new(0, 120, 0, 210)}):Play()
    else 
        TweenService:Create(dropdownListFrame, TweenInfo.new(0.2), {Size = UDim2.new(0, 0, 0, 210)}):Play()
        task.wait(0.2)
        dropdownListFrame.Visible = false 
    end
end)

-- EVENTOS BASE
saveButton.MouseButton1Click:Connect(function() 
    if textBox.Text ~= "" and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then 
        if not savedPositions[textBox.Text] then
            table.insert(orderedNames, textBox.Text)
        end
        savedPositions[textBox.Text] = LocalPlayer.Character.HumanoidRootPart.CFrame
        saveToStorage()
        textBox.Text = "" 
        refreshDropdown()
    end 
end)

tpButton.MouseButton1Click:Connect(function() 
    if savedPositions[textBox.Text] and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then 
        LocalPlayer.Character.HumanoidRootPart.CFrame = savedPositions[textBox.Text]
    end 
end)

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

local currentTween = nil
local isTweening = false

tweenTpButton.MouseButton1Click:Connect(function()
    if isTweening and currentTween then
        currentTween:Cancel()
        isTweening = false
        tweenTpButton.Text = "Tween Tp"
        return
    end
    if savedPositions[textBox.Text] and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local targetCFrame = savedPositions[textBox.Text]
        local distance = (hrp.Position - targetCFrame.Position).Magnitude
        local timeToTake = distance / tweenSpeed
        local tweenInfo = TweenInfo.new(timeToTake, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        currentTween = TweenService:Create(hrp, tw