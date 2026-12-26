local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t
local Foundation = require(CorePackages.Packages.Foundation)
local Skeleton = Foundation.Skeleton

local PlayerPermissionsModule = require(CoreGui.RobloxGui.Modules.PlayerPermissionsModule)

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Resources.Constants)
local Divider = require(Package.Components.Divider)
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local withLocalization = require(Package.Localization.withLocalization)

local coreScriptVersionEnabled = game:GetEngineFeature("CoreScriptVersionEnabled")

local GetFFlagNewEventIngestPlayerScriptsDimensions = require(RobloxGui.Modules.Flags.GetFFlagNewEventIngestPlayerScriptsDimensions)
local GetFFlagRemoveAssetVersionEndpoint = require(RobloxGui.Modules.Flags.GetFFlagRemoveAssetVersionEndpoint)

local VersionReporter = Roact.PureComponent:extend("VersionReporter")
VersionReporter.validateProps = t.strictInterface({ LayoutOrder = t.integer })

local function inferPlayerScriptStatus(instance)
	local playerScriptsLoader = instance:FindFirstChild("PlayerScriptsLoader")
	local playerModule = instance:FindFirstChild("PlayerModule")

	local v

	if playerScriptsLoader ~= nil and playerModule ~= nil then
		if playerModule.Archivable or playerScriptsLoader.Archivable then
			v = Constants.PlayerScriptStatusStrings.PossiblyCustom
		else
			v = Constants.PlayerScriptStatusStrings.Default
		end
	else
		local cameraScript = instance:FindFirstChild("CameraScript")
		local controlScript = instance:FindFirstChild("ControlScript")
		if cameraScript ~= nil or controlScript ~= nil then
			v = Constants.PlayerScriptStatusStrings.CustomOld
		else
			v = Constants.PlayerScriptStatusStrings.Custom
		end
	end

	RbxAnalyticsService:SetRBXEventStream(
		Constants.AnalyticsTargetName,
		"player_scripts_status",
		"player_scripts_status_action",
		{
			defaultPlayerScripts = v == Constants.PlayerScriptStatusStrings.Default,
			placeID = tostring(game.PlaceId),
			rawValue = if GetFFlagNewEventIngestPlayerScriptsDimensions() then v else nil,
			context = GetFFlagNewEventIngestPlayerScriptsDimensions() and "IGMv2" or nil,
		}
	)

	return v
end

function VersionReporter:init()
	local playerScriptStatus = "PlayerScript Status: Unknown"
	local starterPlayerScripts = StarterPlayer:FindFirstChild("StarterPlayerScripts")
	if starterPlayerScripts then
		playerScriptStatus = inferPlayerScriptStatus(starterPlayerScripts)
	else
		self.playerScriptsAddedConnection = StarterPlayer.ChildAdded:Connect(function(child)
			if child.Name == "StarterPlayerScripts" then
				self.playerScriptsAddedConnection:Disconnect()
				self.playerScriptsAddedConnection = nil
				self:setState({ playerScriptStatus = inferPlayerScriptStatus(child) })
			end
		end)
	end

	self:setState({
		baseUrl = ContentProvider.BaseUrl,
		clientVersion = RunService:GetRobloxVersion(),
		isAdmin = false,
		latestPlaceVersion = nil,
		placeVersion = game.PlaceVersion,
		serverVersion = nil,
		playerScriptStatus = playerScriptStatus,
		coreScriptVersion = coreScriptVersionEnabled and RunService:GetCoreScriptVersion() or nil,
	})
end

function VersionReporter:render()
	local hasServerVersion = self.state.serverVersion ~= nil
	local hasLatestPlaceVersion = self.state.latestPlaceVersion ~= nil
	local flag = not self.state.baseUrl:find("www.roblox.com")

	local v = flag or self.state.isAdmin

	return withLocalization({
		clientVersion = {
			"CoreScripts.InGameMenu.GameSettings.ClientVersion",
			CLIENT_VERSION = self.state.clientVersion,
		},
		serverVersion = {
			"CoreScripts.InGameMenu.GameSettings.ServerVersion",
			SERVER_VERSION = self.state.serverVersion,
		},
		placeVersion = {
			hasLatestPlaceVersion and "CoreScripts.InGameMenu.GameSettings.PlaceVersionWithLatest"
				or "CoreScripts.InGameMenu.GameSettings.PlaceVersion",
			PLACE_VERSION = self.state.placeVersion,
			LATEST_PLACE_VERSION = self.state.latestPlaceVersion,
		},
		coreScriptVersion = coreScriptVersionEnabled and {
			"CoreScripts.InGameMenu.GameSettings.ClientCoreScriptVersion",
			CLIENT_CORESCRIPT_VERSION = self.state.coreScriptVersion,
		} or nil,
	})(function(props)
		local clientVersion = props.clientVersion

		local success, result = pcall(function()
			return RunService.ClientGitHash
		end)

		if success then
			clientVersion = string.format("%s (%.6s)", clientVersion, result)
		end

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 80),
			LayoutOrder = self.props.LayoutOrder,
		}, {
			Padding = Roact.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 14),
				PaddingLeft = UDim.new(0, 24),
				PaddingBottom = UDim.new(0, 14),
			}),
			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10),
			}),
			ClientVersion = Roact.createElement(ThemedTextLabel, {
				themeKey = "TextDefault",
				fontKey = "Footer",
				Text = clientVersion,
				LayoutOrder = 1,
				Size = UDim2.new(1, -24, 0, 14),
			}),
			ServerVersion = Roact.createElement(ThemedTextLabel, {
				themeKey = "TextDefault",
				fontKey = "Footer",
				Text = hasServerVersion and props.serverVersion or "",
				LayoutOrder = 2,
				Size = UDim2.new(1, -24, 0, 14),
			}, {
				not hasServerVersion and Roact.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 1, 0),
				}),
			}),
			PlaceVersion = Roact.createElement(ThemedTextLabel, {
				themeKey = "TextDefault",
				fontKey = "Footer",
				Text = props.placeVersion,
				LayoutOrder = 3,
				Size = UDim2.new(1, -24, 0, 14),
			}),
			Divider = (flag or v) and Roact.createElement(Divider, {
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = 4,
			}),
			PlayerScriptStatus = v and Roact.createElement(ThemedTextLabel, {
				themeKey = "TextDefault",
				fontKey = "Footer",
				Text = self.state.playerScriptStatus,
				LayoutOrder = 5,
				Size = UDim2.new(1, -24, 0, 14),
			}),
			Environment = flag and Roact.createElement(ThemedTextLabel, {
				themeKey = "TextDefault",
				fontKey = "Footer",
				Text = ("Base URL: %s"):format(self.state.baseUrl),
				LayoutOrder = 6,
				Size = UDim2.new(1, -24, 0, 14),
			}),
			Divider2 = coreScriptVersionEnabled and Roact.createElement(Divider, {
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = 7,
			}),
			CoreScriptVersion = coreScriptVersionEnabled and Roact.createElement(ThemedTextLabel, {
				themeKey = "TextDefault",
				fontKey = "Footer",
				Text = props.coreScriptVersion,
				LayoutOrder = 8,
				Size = UDim2.new(1, -24, 0, 14),
			}),
			VersionWatcher = Roact.createElement(ExternalEventConnection, {
				event = game:GetPropertyChangedSignal("PlaceVersion"),
				callback = function()
					self:setState({ placeVersion = game.PlaceVersion })
				end,
			}),
		})
	end)
end

function VersionReporter:didMount()
	self.mounted = true

	coroutine.wrap(function()
		local getServerVersion = RobloxReplicatedStorage:WaitForChild("GetServerVersion", math.huge)
		local serverVersion = getServerVersion:InvokeServer()

		if self.mounted then
			self:setState({ serverVersion = serverVersion })
		end
	end)()

	if not GetFFlagRemoveAssetVersionEndpoint() then
		coroutine.wrap(function()
			pcall(function()
				local async = HttpRbxApiService:GetAsync(string.format("assets/%d/versions", game.PlaceId))
				local decoded = HttpService:JSONDecode(async)
				local versionNumber = decoded[1].VersionNumber

				if self.mounted then
					self:setState({ latestPlaceVersion = versionNumber })
				end
			end)
		end)()
	end

	coroutine.wrap(function()
		local isAdmin = PlayerPermissionsModule.IsPlayerAdminAsync(Players.LocalPlayer)

		if self.mounted then
			self:setState({ isAdmin = isAdmin })
		end
	end)()
end

function VersionReporter:willUnmount()
	self.mounted = false
	if self.playerScriptsAddedConnection then
		self.playerScriptsAddedConnection:Disconnect()
	end
end

return VersionReporter