-- NightBlox v31.0 - loader + splash animation
-- Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/N1ghtm4r30/NightBlox/main/NightBlox.lua"))()
--
-- Also works from the old repository name (redzhub): both bases are tried.
-- Files required in the same folder: NightBlox.lua, NightBlox_UI.lua, core.lua, ui.lua

local NB = {
	Version = "31.0",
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

	local gui = Instance.new("ScreenGui")
	gui.Name = "NightBlox_Splash"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = nbGetParent()

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.fromRGB(7, 9, 24)
	background.BorderSizePixel = 0
	background.Parent = gui

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 35
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 10, 28)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(26, 18, 70)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 15, 34)),
	})
	gradient.Parent = background

	-- soft glow circles
	for i, spec in ipairs({
		{ 0.18, 0.22, 320, Color3.fromRGB(0, 229, 255), 0.9 },
		{ 0.82, 0.78, 380, Color3.fromRGB(139, 92, 246), 0.9 },
	}) do
		local glow = Instance.new("Frame")
		glow.Size = UDim2.fromOffset(spec[3], spec[3])
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(spec[1], spec[2])
		glow.BackgroundColor3 = spec[4]
		glow.BackgroundTransparency = spec[5]
		glow.BorderSizePixel = 0
		glow.Parent = background

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = glow
	end

	-- snow particles (splash only)
	local snow = {}
	for i = 1, 26 do
		local flake = Instance.new("TextLabel")
		flake.Text = "❄"
		flake.BackgroundTransparency = 1
		flake.TextColor3 = Color3.fromRGB(232, 245, 255)
		flake.TextTransparency = 0.35 + math.random() * 0.45
		flake.TextSize = 9 + math.random(0, 14)
		flake.Font = Enum.Font.GothamBold
		flake.Size = UDim2.fromOffset(26, 26)
		flake.AnchorPoint = Vector2.new(0.5, 0.5)
		flake.Position = UDim2.new(math.random(), 0, math.random(), 0)
		flake.Parent = background
		snow[i] = {
			Object = flake,
			X = math.random(),
			Y = math.random(),
			Speed = 0.035 + math.random() * 0.09,
			Drift = 0.008 + math.random() * 0.022,
			Phase = math.random() * 6.28,
		}
	end

	task.spawn(function()
		while splashAlive and gui.Parent do
			local t = os.clock()
			gradient.Offset = Vector2.new(math.sin(t * 0.45) * 0.12, math.cos(t * 0.3) * 0.08)

			for _, flake in ipairs(snow) do
				flake.Y = flake.Y + flake.Speed * 0.03
				if flake.Y > 1.06 then
					flake.Y = -0.06
					flake.X = math.random()
				end
				flake.Object.Position = UDim2.new(flake.X + math.sin(t * 1.1 + flake.Phase) * flake.Drift, 0, flake.Y, 0)
				flake.Object.Rotation = flake.Object.Rotation + 0.7
			end

			task.wait(0.03)
		end
	end)

	-- logo
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.new(0.5, 0, 0.4, 18)
	title.Size = UDim2.new(0.9, 0, 0, math.clamp(viewport.X * 0.085, 46, 96))
	title.Text = "NIGHTBLOX"
	title.Font = Enum.Font.GothamBlack
	title.TextSize = math.clamp(viewport.X * 0.062, 34, 76)
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextTransparency = 1
	title.Parent = background

	local titleGradient = Instance.new("UIGradient")
	titleGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 229, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 122, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
	})
	titleGradient.Parent = title

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.BackgroundTransparency = 1
	subtitle.AnchorPoint = Vector2.new(0.5, 0.5)
	subtitle.Position = UDim2.new(0.5, 0, 0.4, -46)
	subtitle.Size = UDim2.new(0.9, 0, 0, 24)
	subtitle.Text = "BLOX FRUITS  •  UPDATE 31  •  NOËL 2026"
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextSize = 13
	subtitle.TextColor3 = Color3.fromRGB(166, 190, 235)
	subtitle.TextTransparency = 1
	subtitle.Parent = background

	-- loading bar
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.new(0.5, 0, 0.4, 62)
	bar.Size = UDim2.new(0, math.clamp(viewport.X * 0.32, 220, 420), 0, 6)
	bar.BackgroundColor3 = Color3.fromRGB(24, 30, 62)
	bar.BorderSizePixel = 0
	bar.Parent = background

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(1, 0)
	barCorner.Parent = bar

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(0, 229, 255)
	fill.BorderSizePixel = 0
	fill.Parent = bar

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 229, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 92, 246)),
	})
	fillGradient.Parent = fill

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.AnchorPoint = Vector2.new(0.5, 0.5)
	status.Position = UDim2.new(0.5, 0, 0.4, 86)
	status.Size = UDim2.new(0.9, 0, 0, 20)
	status.Text = "Initialisation..."
	status.Font = Enum.Font.GothamMedium
	status.TextSize = 12
	status.TextColor3 = Color3.fromRGB(150, 170, 210)
	status.Parent = background

	local percent = Instance.new("TextLabel")
	percent.Name = "Percent"
	percent.BackgroundTransparency = 1
	percent.AnchorPoint = Vector2.new(0.5, 0.5)
	percent.Position = UDim2.new(0.5, 0, 0.4, 106)
	percent.Size = UDim2.new(0.9, 0, 0, 18)
	percent.Text = "0%"
	percent.Font = Enum.Font.GothamBold
	percent.TextSize = 12
	percent.TextColor3 = Color3.fromRGB(0, 229, 255)
	percent.Parent = background

	local footer = Instance.new("TextLabel")
	footer.BackgroundTransparency = 1
	footer.AnchorPoint = Vector2.new(0.5, 1)
	footer.Position = UDim2.new(0.5, 0, 1, -16)
	footer.Size = UDim2.new(0.9, 0, 0, 16)
	footer.Text = "NightBlox v" .. NB.Version .. "  •  by N1ghtm4r30"
	footer.Font = Enum.Font.Gotham
	footer.TextSize = 11
	footer.TextColor3 = Color3.fromRGB(120, 136, 172)
	footer.TextTransparency = 0.2
	footer.Parent = background

	-- intro animations
	title.Position = UDim2.new(0.5, 0, 0.4, 40)
	nbTween(title, 0.7, {
		Position = UDim2.new(0.5, 0, 0.4, 0),
		TextTransparency = 0,
	}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	subtitle.Position = UDim2.new(0.5, 0, 0.4, -28)
	nbTween(subtitle, 0.7, {
		Position = UDim2.new(0.5, 0, 0.4, -46),
		TextTransparency = 0,
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	bar.BackgroundTransparency = 1
	fill.BackgroundTransparency = 1
	status.TextTransparency = 1
	percent.TextTransparency = 1
	task.delay(0.25, function()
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
