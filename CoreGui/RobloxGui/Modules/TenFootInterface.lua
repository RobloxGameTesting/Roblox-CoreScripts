local color = Color3.new(27 / 255, 252 / 255, 107 / 255)

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Players = game:GetService("Players")
local CorePackages = game:GetService("CorePackages")

local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local isTenFootInterface = require(CorePackages.Workspace.Packages.AppCommonLib).isTenFootInterface

local tenFootInterface = isTenFootInterface()

local function CreateModule()
	local module = {}
	module.Container = nil

	local entries = {}
	local bindableEvent = Instance.new("BindableEvent")
	local bindableEvent2 = Instance.new("BindableEvent")

	local function createContainer()
		if not module.Container then
			module.Container = Create("ImageButton")(
				{
					Name = "TopRightContainer",
					Size = UDim2.new(0, 350, 0, 100),
					Position = UDim2.new(1, -415, 0, 10),
					AutoButtonColor = false,
					Image = "",
					Active = false,
					BackgroundTransparency = 1,
					Parent = RobloxGui,
				}
			)
		end
	end

	function removeFromDisplayStack(entry)
		local start

		for i = 1, #entries do
			if entries[i] == entry then
				start = i + 1
				break
			end
		end

		local guiObject = entry
		for i = start, #entries do
			local entry2 = entries[i]
			entry2.Position = UDim2.new(
				entry2.Position.X.Scale,
				entry2.Position.X.Offset,
				entry2.Position.Y.Scale,
				guiObject.AbsolutePosition.Y
			)
			guiObject = entry2
		end
		bindableEvent:Fire()
	end

	function addBackToDisplayStack(entry)
		local start = 0

		for i = 1, #entries do
			if entries[i] == entry then
				start = i + 1
				break
			end
		end

		local guiObject = entry
		for i = start, #entries do
			local entry2 = entries[i]
			local yOffset = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y + 4
			entry2.Position = UDim2.new(
				entry2.Position.X.Scale,
				entry2.Position.X.Offset,
				entry2.Position.Y.Scale,
				yOffset
			)
			guiObject = entry2
		end
		bindableEvent:Fire()
	end

	function addToDisplayStack(entry)
		local entry2
		if #entries > 0 then
			entry2 = entries[#entries]
		end
		entries[#entries + 1] = entry

		local yOffset = 0
		if entry2 then
			yOffset = entry2.AbsolutePosition.Y + entry2.AbsoluteSize.Y + 4
		end

		entry.Position = UDim2.new(
			entry.Position.X.Scale,
			entry.Position.X.Offset,
			entry.Position.Y.Scale,
			yOffset
		)

		createContainer()
		entry.Parent = module.Container

		entry.Changed:connect(function(kind)
			if kind == "Visible" then
				if entry.Visible then
					addBackToDisplayStack(entry)
				else
					removeFromDisplayStack(entry)
				end
			end
		end)
		bindableEvent:Fire()
	end

	function module:CreateHealthBar()
		module.HealthContainer = Create("Frame")({
			Name = "HealthContainer",
			Size = UDim2.new(1, -86, 0, 50),
			Position = UDim2.new(0, 92, 0, 0),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.5,
		})

		local frame = Create("Frame")({
			Name = "HealthFillHolder",
			Size = UDim2.new(1, -10, 1, -10),
			Position = UDim2.new(0, 5, 0, 5),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Parent = module.HealthContainer,
		})

		local frame2 = Create("Frame")({
			Name = "HealthFill",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 0,
			BackgroundColor3 = color,
			Parent = frame,
		})

		Create("TextLabel")({
			Name = "HealthText",
			Size = UDim2.new(0, 98, 0, 50),
			Position = UDim2.new(0, -100, 0, 0),
			BackgroundTransparency = 0.5,
			BackgroundColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.SourceSans,
			FontSize = Enum.FontSize.Size36,
			Text = "Health",
			TextColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = module.HealthContainer,
		})

		local textLabel = Create("TextLabel")({ Visible = false })

		local textLabel2 = Create("TextLabel")({ Visible = false })

		addToDisplayStack(module.HealthContainer)
		createContainer()

		module.HealthContainer.Changed:connect(function()
			bindableEvent2:Fire()
		end)

		return module.Container, textLabel, module.HealthContainer, frame2, textLabel2
	end

	function module:CreateAccountType(text)
		module.AccountTypeContainer = Create("Frame")({
			Name = "AccountTypeContainer",
			Size = UDim2.new(0, 50, 0, 50),
			Position = UDim2.new(1, -55, 0, 10),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.5,
			Parent = RobloxGui,
		})

		Create("TextLabel")({
			Name = "AccountTypeText",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.SourceSans,
			FontSize = Enum.FontSize.Size36,
			Text = text,
			TextColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = module.AccountTypeContainer,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
	end

	function module:SetupTopStat()
		local v = true
		local currentDisplayedStat
		local changedConnection
		local ancestryChangedConnection
		local childAddedConnection
		local frame

		local function makeTenFootInterfaceStat()
			if frame then return end

			frame = Create("Frame")({
				Name = "OneStatFrame",
				Size = UDim2.new(1, 0, 0, 36),
				Position = UDim2.new(0, 0, 0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			})
			local textLabel = Create("TextLabel")({
				Name = "StatName",
				Size = UDim2.new(0.5, 0, 0, 36),
				BackgroundTransparency = 1,
				Font = Enum.Font.SourceSans,
				FontSize = Enum.FontSize.Size36,
				TextStrokeColor3 = Color3.new(104 / 255, 104 / 255, 104 / 255),
				TextStrokeTransparency = 0,
				Text = " StatName:",
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Parent = frame,
			})
			local statValue = textLabel:clone()
			statValue.Position = UDim2.new(0.5, 0, 0, 0)
			statValue.Name = "StatValue"
			statValue.Text = "123,643,231"
			statValue.TextXAlignment = Enum.TextXAlignment.Right
			statValue.Parent = frame

			addToDisplayStack(frame)
		end

		local updateTenFootStat

		local function setDisplayedStat(displayedStat)
			if changedConnection then
				changedConnection:disconnect()
				changedConnection = nil
			end
			if ancestryChangedConnection then
				ancestryChangedConnection:disconnect()
				ancestryChangedConnection = nil
			end

			currentDisplayedStat = displayedStat

			if currentDisplayedStat then
				makeTenFootInterfaceStat()
				updateTenFootStat(currentDisplayedStat)
				ancestryChangedConnection = currentDisplayedStat.AncestryChanged:connect(function()
					updateTenFootStat(currentDisplayedStat, "Parent")
				end)
				changedConnection = currentDisplayedStat.Changed:connect(function(p)
					updateTenFootStat(currentDisplayedStat, p)
				end)
			end
		end

		function updateTenFootStat(currentDisplayedStat, kind)
			if kind and kind == "Parent" then
				frame.StatName.Text = ""
				frame.StatValue.Text = ""
				setDisplayedStat(nil)

				tenFootInterfaceChanged()
			elseif v then
				frame.StatName.Text = " " .. tostring(currentDisplayedStat.Name) .. ":"
				frame.StatValue.Text = tostring(currentDisplayedStat.Value)
			else
				frame.StatName.Text = ""
				frame.StatValue.Text = ""
			end
		end

		local function isValidStat(instance): boolean
			return instance:IsA("StringValue")
				or instance:IsA("IntValue")
				or instance:IsA("BoolValue")
				or instance:IsA("NumberValue")
				or instance:IsA("DoubleConstrainedValue")
				or instance:IsA("IntConstrainedValue")
		end

		local function tenFootInterfaceNewStat(child) -- 2 equivalent calls inferred from this helper
			if not currentDisplayedStat and isValidStat(child) then
				setDisplayedStat(child)
			end
		end

		local localPlayer = Players.LocalPlayer
		while not localPlayer do
			Players.PlayerAdded:wait()
			localPlayer = Players.LocalPlayer
		end

		function tenFootInterfaceChanged()
			local leaderstats = localPlayer:FindFirstChild("leaderstats")
			if leaderstats then
				local children = leaderstats:GetChildren()
				for i = 1, #children do
					tenFootInterfaceNewStat(children[i]) -- inferred equivalent call
				end
				if childAddedConnection then childAddedConnection:disconnect() end
				childAddedConnection = leaderstats.ChildAdded:connect(function(child)
					tenFootInterfaceNewStat(child) -- inferred equivalent call
				end)
			end
		end

		local leaderstats = localPlayer:FindFirstChild("leaderstats")
		if leaderstats then
			tenFootInterfaceChanged()
		else
			localPlayer.ChildAdded:connect(tenFootInterfaceChanged)
		end

		local functions = {}

		function functions:SetTopStatEnabled(topStatEnabled)
			v = topStatEnabled
			if currentDisplayedStat then
				updateTenFootStat(currentDisplayedStat, "")
			end
		end

		return functions
	end

	return module
end

local TenFootInterface = {}

local module = CreateModule()

function TenFootInterface:IsEnabled()
	return tenFootInterface
end

function TenFootInterface:CreateHealthBar()
	return module:CreateHealthBar()
end

function TenFootInterface:CreateAccountType(p)
	return module:CreateAccountType(p)
end

function TenFootInterface:SetupTopStat()
	return module:SetupTopStat()
end

return TenFootInterface