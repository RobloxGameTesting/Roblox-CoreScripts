local CoreGui = game:GetService("CoreGui")

local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local AdSession = require(InterstitialAdPlayer.AdSession)
local Environment = require(InterstitialAdPlayer.Environment)
local InterstitialAdPlayerContainer = require(InterstitialAdPlayer.Player.InterstitialAdPlayerContainer)
local Providers = require(InterstitialAdPlayer.Providers)
local types = require(InterstitialAdPlayer.types)

local FFlagLuaAppInterstitialAdCreativeFields = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdCreativeFields)
local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)
local FFlagLuaAppStudioPrerollAdSimulation = require(InterstitialAdPlayer.Flags.FFlagLuaAppStudioPrerollAdSimulation)

local function screenGui(name: string, displayOrder: number, screenInsets) -- 2 equivalent calls inferred from this helper
	local screenGui2 = Instance.new("ScreenGui")
	screenGui2.Name = name
	screenGui2.DisplayOrder = displayOrder
	screenGui2.IgnoreGuiInset = true
	screenGui2.ResetOnSpawn = false
	screenGui2.ScreenInsets = screenInsets
	screenGui2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui2.Parent = CoreGui
	return screenGui2
end

local function OverlayStyleLink(props)
	local styleSheet = Foundation.Hooks.useStyleSheet()
	return ReactRoblox.createPortal(React.createElement("StyleLink", { StyleSheet = styleSheet }), props.overlayGui)
end

local function missingField(config): string?
	if type(config.video) ~= "string" or config.video == "" then
		return "video"
	elseif type(config.creativeAssetId) ~= "string" or config.creativeAssetId == "" then
		return "creativeAssetId"
	end
	local trackingData = config.trackingData

	if
		type(trackingData) ~= "table"
		or type(trackingData.encryptedAdTrackingData) ~= "string"
		or trackingData.encryptedAdTrackingData == ""
		or type(trackingData.encryptionMetadata) ~= "string"
		or trackingData.encryptionMetadata == ""
	then
		return "trackingData"
	end
	return nil
end

local list = {}

if FFlagLuaAppInterstitialAdPlayerR5 then
	table.insert(list, "advertiserLogo")
end

if FFlagLuaAppInterstitialAdCreativeFields then
	table.insert(list, "endCardTitle")
	table.insert(list, "displayUrl")
end

local function withShownStringsChecked(props)
	local config = props.config
	local config2
	for _, item in list do
		local entry = config[item]
		if entry ~= nil and (type(entry) ~= "string" or entry == "") then
			local v = config2 or table.clone(config)
			v[item] = nil
			config2 = v
		end
	end
	if config2 == nil then
		return props
	end
	local clone = table.clone(props)
	clone.config = config2
	return clone
end

local function mount(props, p)
	local missingField2 = missingField(props.config)
	if missingField2 then
		warn(`InterstitialAdPlayer: the ad has no valid {missingField2}, so it doesn't play`)
		props.reportResult(AdSession.Result.Failed, 0)
		props.reportReadyToEnter()
		return function() end
	end
	local host = if #list > 0 then withShownStringsChecked(props) else props

	local screenGui2 = screenGui("InterstitialAdPlayer", 1, Enum.ScreenInsets.DeviceSafeInsets) -- inferred equivalent call
	local overlayGui = screenGui("InterstitialAdOverlay", 2, Enum.ScreenInsets.None) -- inferred equivalent call

	local root = ReactRoblox.createRoot(screenGui2)
	root:render(React.createElement(Foundation.FoundationProvider, { overlayGui = overlayGui }, {
		OverlayStyleLink = React.createElement(OverlayStyleLink, { overlayGui = overlayGui }),
		Providers = React.createElement(Providers, nil, {
			Player = React.createElement(InterstitialAdPlayerContainer, {
				host = host,
				environment = if FFlagLuaAppStudioPrerollAdSimulation and p then p else Environment.default(),
			}),
		}),
	}))

	return function()
		root:unmount()
		screenGui2:Destroy()
		overlayGui:Destroy()
	end
end

return { mount = mount }