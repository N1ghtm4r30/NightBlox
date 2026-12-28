-- NightBlox v31.1 Obsidian - loader + splash animation
-- Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/N1ghtm4r30/NightBlox/main/NightBlox.lua"))()
--
-- Also works from the old repository name (redzhub): both bases are tried.
-- Files required in the same folder: NightBlox.lua, NightBlox_UI.lua, core.lua, ui.lua

local NB = {
	Version = "31.1",
	Repos = {
		"https://raw.githubusercontent.com/N1ghtm4r30/NightBlox/main/",
		"https://raw.githubusercontent.com/N1ghtm4r30/redzhub/main/",
	},
	Files = {
		UI = "NightBlox_UI.lua",
		Core = "core.lua",
		Library = "ui.lua",
	},
}

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local function nbGetParent()
	if gethui then
		local ok, parent = pcall(gethui)

		if ok and parent then
			return parent
		end
	end

	return CoreGui
end

local function nbTween(instance, duration, properties, style, direction)
	local ok, tween = pcall(function()
		return TweenService:Create(
			instance,
			TweenInfo.new(duration, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
			properties
		)
	end)

	if ok and tween then
		tween:Play()
		return tween
	end
end

-- ---------------------------------------------------------------------------
-- Splash
-- ---------------------------------------------------------------------------
local splashAlive = true
local controls

local function createSplash()
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local AMBER = Color3.fromRGB(255, 170, 0)
	local EMBER = Color3.fromRGB(255, 120, 32)

	local function mk(className, parent)
		local inst = Instance.new(className)
		inst.Parent = parent
		return inst
	end

	-- backdrop ---------------------------------------------------------------
	local gui = mk("ScreenGui", nbGetParent())
	gui.Name = "NightBlox_Splash"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local background = mk("Frame", gui)
	background.Name = "Background"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.fromRGB(8, 7, 10)
	background.BackgroundTransparency = 0.18
	background.BorderSizePixel = 0

	local gradient = mk("UIGradient", background)
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 12, 16)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(22, 17, 20)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 8, 12)),
	})

	-- rising embers (cheap: 18 dots, single loop) ------------------------------
	local embers = {}
	for i = 1, 18 do
		local dot = mk("Frame", background)
		dot.Size = UDim2.fromOffset(4, 4)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.BackgroundColor3 = (i % 2 == 0) and AMBER or EMBER
		dot.BackgroundTransparency = 0.35 + math.random() * 0.45
		dot.BorderSizePixel = 0
		mk("UICorner", dot).CornerRadius = UDim.new(1, 0)
		embers[i] = {
			Object = dot,
			X = math.random(),
			Y = 0.15 + math.random() * 0.9,
			Speed = 0.02 + math.random() * 0.05,
			Phase = math.random() * 6.28,
		}
	end

	-- centered obsidian card ---------------------------------------------------
	local cardW = math.min(viewport.X * 0.88, 480)
	local card = mk("Frame", background)
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 24)
	card.Size = UDim2.fromOffset(cardW, 318)
	card.BackgroundColor3 = Color3.fromRGB(19, 16, 20)
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	mk("UICorner", card).CornerRadius = UDim.new(0, 14)

	local stroke = mk("UIStroke", card)
	stroke.Color = AMBER
	stroke.Thickness = 2
	stroke.Transparency = 0.55

	local accent = mk("Frame", card)
	accent.Position = UDim2.new(0, 28, 0, 0)
	accent.Size = UDim2.new(0, 72, 0, 4)
	accent.BackgroundColor3 = AMBER
	accent.BackgroundTransparency = 1
	accent.BorderSizePixel = 0
	mk("UICorner", accent).CornerRadius = UDim.new(1, 0)
	local accentGrad = mk("UIGradient", accent)
	accentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, AMBER),
		ColorSequenceKeypoint.new(1, EMBER),
	})

	-- emblem: rotated amber diamond with the "N"
	local diamond = mk("Frame", card)
	diamond.AnchorPoint = Vector2.new(0.5, 0.5)
	diamond.Position = UDim2.new(0.5, 0, 0, 78)
	diamond.Size = UDim2.fromOffset(56, 56)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = AMBER
	diamond.BackgroundTransparency = 1
	diamond.BorderSizePixel = 0
	mk("UICorner", diamond).CornerRadius = UDim.new(0, 10)
	local diamondGrad = mk("UIGradient", diamond)
	diamondGrad.Rotation = 45
	diamondGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, AMBER),
		ColorSequenceKeypoint.new(1, EMBER),
	})

	local emblem = mk("TextLabel", card)
	emblem.AnchorPoint = Vector2.new(0.5, 0.5)
	emblem.Position = UDim2.new(0.5, 0, 0, 78)
	emblem.Size = UDim2.fromOffset(56, 56)
	emblem.BackgroundTransparency = 1
	emblem.Text = "N"
	emblem.Font = Enum.Font.GothamBlack
	emblem.TextSize = 30
	emblem.TextColor3 = Color3.fromRGB(26, 17, 0)
	emblem.TextTransparency = 1

	-- title / subtitle ---------------------------------------------------------
	local title = mk("TextLabel", card)
	title.Name = "Title"
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.new(0.5, 0, 0, 134)
	title.Size = UDim2.new(1, -48, 0, 44)
	title.BackgroundTransparency = 1
	title.RichText = true
	title.Text = 'NIGHT<font color="#FFAA00">BLOX</font>'
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 36
	title.TextColor3 = Color3.fromRGB(245, 240, 232)
	title.TextTransparency = 1

	local subtitle = mk("TextLabel", card)
	subtitle.Name = "Subtitle"
	subtitle.AnchorPoint = Vector2.new(0.5, 0.5)
	subtitle.Position = UDim2.new(0.5, 0, 0, 164)
	subtitle.Size = UDim2.new(1, -48, 0, 20)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = "OBSIDIAN GOLD  •  BLOX FRUITS  •  UPDATE 31"
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextSize = 12
	subtitle.TextColor3 = Color3.fromRGB(198, 187, 177)
	subtitle.TextTransparency = 1

	-- version chip -------------------------------------------------------------
	local chip = mk("Frame", card)
	chip.AnchorPoint = Vector2.new(1, 0)
	chip.Position = UDim2.new(1, -20, 0, 16)
	chip.Size = UDim2.fromOffset(64, 24)
	chip.BackgroundColor3 = Color3.fromRGB(46, 34, 10)
	chip.BackgroundTransparency = 1
	chip.BorderSizePixel = 0
	mk("UICorner", chip).CornerRadius = UDim.new(1, 0)

	local chipText = mk("TextLabel", chip)
	chipText.Size = UDim2.fromScale(1, 1)
	chipText.BackgroundTransparency = 1
	chipText.Text = "v" .. NB.Version
	chipText.Font = Enum.Font.GothamBold
	chipText.TextSize = 12
	chipText.TextColor3 = AMBER
	chipText.TextTransparency = 1

	-- status row + progress bar ------------------------------------------------
	local status = mk("TextLabel", card)
	status.Name = "Status"
	status.AnchorPoint = Vector2.new(0, 0.5)
	status.Position = UDim2.new(0, 28, 0, 218)
	status.Size = UDim2.new(1, -132, 0, 20)
	status.BackgroundTransparency = 1
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = "Initialisation..."
	status.Font = Enum.Font.GothamMedium
	status.TextSize = 12
	status.TextColor3 = Color3.fromRGB(198, 187, 177)

	local percent = mk("TextLabel", card)
	percent.Name = "Percent"
	percent.AnchorPoint = Vector2.new(1, 0.5)
	percent.Position = UDim2.new(1, -28, 0, 218)
	percent.Size = UDim2.new(0, 72, 0, 20)
	percent.BackgroundTransparency = 1
	percent.TextXAlignment = Enum.TextXAlignment.Right
	percent.Text = "0%"
	percent.Font = Enum.Font.GothamBold
	percent.TextSize = 14
	percent.TextColor3 = AMBER

	local bar = mk("Frame", card)
	bar.Name = "Bar"
	bar.Position = UDim2.new(0, 28, 0, 244)
	bar.Size = UDim2.new(1, -56, 0, 8)
	bar.BackgroundColor3 = Color3.fromRGB(40, 33, 36)
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	mk("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = mk("Frame", bar)
	fill.Name = "Fill"
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = AMBER
	fill.BackgroundTransparency = 1
	fill.BorderSizePixel = 0
	mk("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local fillGrad = mk("UIGradient", fill)
	fillGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, AMBER),
		ColorSequenceKeypoint.new(1, EMBER),
	})

	local footer = mk("TextLabel", card)
	footer.AnchorPoint = Vector2.new(0.5, 0.5)
	footer.Position = UDim2.new(0.5, 0, 0, 284)
	footer.Size = UDim2.new(1, -48, 0, 16)
	footer.BackgroundTransparency = 1
	footer.Text = "NightBlox Obsidian  •  by N1ghtm4r30"
	footer.Font = Enum.Font.Gotham
	footer.TextSize = 11
	footer.TextColor3 = Color3.fromRGB(150, 140, 130)
	footer.TextTransparency = 1

	-- ember animation loop -----------------------------------------------------
	task.spawn(function()
		while splashAlive and gui.Parent do
			local t = os.clock()
			gradient.Offset = Vector2.new(math.sin(t * 0.4) * 0.08, math.cos(t * 0.3) * 0.05)

			for _, ember in ipairs(embers) do
				ember.Y = ember.Y - ember.Speed * 0.03
				if ember.Y < -0.04 then
					ember.Y = 1.04
					ember.X = math.random()
				end
				ember.Object.Position = UDim2.new(ember.X + math.sin(t * 1.3 + ember.Phase) * 0.012, 0, ember.Y, 0)
			end

			task.wait(0.03)
		end
	end)

	-- intro --------------------------------------------------------------------
	nbTween(card, 0.55, {
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 0.08,
	}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	nbTween(accent, 0.55, { BackgroundTransparency = 0 })
	nbTween(diamond, 0.55, { BackgroundTransparency = 0 })
	nbTween(emblem, 0.55, { TextTransparency = 0 })
	nbTween(title, 0.55, { TextTransparency = 0 })
	nbTween(subtitle, 0.55, { TextTransparency = 0 })
	nbTween(chip, 0.55, { BackgroundTransparency = 0.25 })
	nbTween(chipText, 0.55, { TextTransparency = 0 })
	nbTween(footer, 0.55, { TextTransparency = 0.25 })

	task.delay(0.2, function()
		if not splashAlive then
			return
		end
		nbTween(bar, 0.4, { BackgroundTransparency = 0 })
		nbTween(fill, 0.4, { BackgroundTransparency = 0 })
		nbTween(status, 0.4, { TextTransparency = 0 })
		nbTween(percent, 0.4, { TextTransparency = 0 })
	end)

	return {
		Gui = gui,
		Background = background,
		Fill = fill,
		Status = status,
		Percent = percent,
	}
end
do
	local ok, result = pcall(createSplash)

	if ok then
		controls = result
	end
end

local function setProgress(fraction, text)
	fraction = math.clamp(fraction, 0, 1)

	if not controls then
		return
	end

	pcall(function()
		nbTween(controls.Fill, 0.35, {
			Size = UDim2.new(fraction, 0, 1, 0),
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		controls.Percent.Text = string.format("%d%%", math.floor(fraction * 100 + 0.5))

		if text then
			controls.Status.Text = text
		end
	end)
end

local function showError(title, detail)
	splashAlive = false

	if controls then
		pcall(function()
			controls.Status.Text = "Erreur : " .. tostring(title)
			controls.Status.TextColor3 = Color3.fromRGB(255, 110, 130)
			controls.Status.TextWrapped = true
			controls.Percent.Text = "Échec du chargement"
			controls.Percent.TextColor3 = Color3.fromRGB(255, 110, 130)
		end)
	end

	warn("[NightBlox] " .. tostring(title) .. " -> " .. tostring(detail))
end

local function hideSplash()
	splashAlive = false

	if not controls then
		return
	end

	local gui = controls.Gui

	task.spawn(function()
		local objects = {}

		for _, item in ipairs(gui:GetDescendants()) do
			if item:IsA("GuiObject") then
				objects[#objects + 1] = item
			end
		end

		for _, item in ipairs(objects) do
			pcall(function()
				if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
					nbTween(item, 0.4, { TextTransparency = 1 })
				end

				if item:IsA("Frame") or item:IsA("TextButton") then
					nbTween(item, 0.4, { BackgroundTransparency = 1 })
				end
			end)
		end

		task.wait(0.45)
		pcall(function()
			gui:Destroy()
		end)
	end)
end

-- ---------------------------------------------------------------------------
-- Asset loading
-- ---------------------------------------------------------------------------
local function httpGet(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)

	if ok and type(body) == "string" and #body > 0 then
		return body
	end

	if ok and type(body) == "string" then
		return nil, "réponse vide"
	end

	if not ok then
		local okAsync, bodyAsync = pcall(function()
			return game:HttpGetAsync(url)
		end)

		if okAsync and type(bodyAsync) == "string" and #bodyAsync > 0 then
			return bodyAsync
		end

		return nil, tostring(body)
	end
end

local function fetchChunk(fileName)
	local errors = {}

	for _, base in ipairs(NB.Repos) do
		for _, suffix in ipairs({ "", "?v=" .. os.time() }) do
			local url = base .. fileName .. suffix
			local body, err = httpGet(url)

			if body then
				local fn, compileErr = loadstring(body, "@" .. fileName)

				if fn then
					return fn, base
				end

				errors[#errors + 1] = fileName .. " (compilation): " .. tostring(compileErr)
			else
				errors[#errors + 1] = fileName .. " (" .. tostring(err) .. ")"
			end
		end
	end

	return nil, table.concat(errors, " | ")
end

if not Players.LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
end

setProgress(0.12, "Connexion à GitHub...")

local uiChunk, baseOrError = fetchChunk(NB.Files.UI)

if not uiChunk then
	showError(NB.Files.UI, baseOrError)
	return
end

local activeBase = baseOrError

setProgress(0.34, "Téléchargement du cœur (core.lua)...")

local coreChunk, coreErr = fetchChunk(NB.Files.Core)

if not coreChunk then
	showError(NB.Files.Core, coreErr)
	return
end

setProgress(0.56, "Téléchargement de l'interface (ui.lua)...")

local libChunk, libErr = fetchChunk(NB.Files.Library)

if not libChunk then
	showError(NB.Files.Library, libErr)
	return
end

setProgress(0.74, "Initialisation du cœur NightBlox...")

local coreOk, coreError = pcall(coreChunk)

if not coreOk then
	showError("core.lua", coreError)
	return
end

setProgress(0.86, "Chargement de la bibliothèque UI...")

local libOk, library = pcall(libChunk)

if not libOk or type(library) ~= "table" or type(library.MakeWindow) ~= "function" then
	showError("ui.lua", libOk and "bibliothèque invalide" or library)
	return
end

getgenv().NightBlox = {
	Version = NB.Version,
	Base = activeBase,
	Library = library,
}

getgenv().NB_Boot = {
	Version = NB.Version,
	Base = activeBase,
	Library = library,
}

setProgress(0.94, "Construction de l'interface NightBlox...")

local uiOk, uiError = pcall(uiChunk)

if not uiOk then
	getgenv().NB_Boot = nil
	showError("NightBlox_UI.lua", uiError)
	return
end

getgenv().NB_Boot = nil
setProgress(1, "Prêt ! Bon jeu avec NightBlox.")
print(string.format("[NightBlox] v%s chargé depuis %s", NB.Version, activeBase))

task.delay(0.45, hideSplash)
