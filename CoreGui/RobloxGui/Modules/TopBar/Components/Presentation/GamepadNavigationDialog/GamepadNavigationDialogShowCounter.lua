local CorePackages = game:GetService("CorePackages")
local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local MockableProxyServices = require(CorePackages.Workspace.Packages.MockableProxyServices)
local VRService = MockableProxyServices.VRService

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local GamepadNavigationDialog = require(script.Parent.GamepadNavigationDialog)

local TopBar = script:FindFirstAncestor("TopBar")
local FFlagGamepadNavigationDialogHideInVR = require(TopBar.Flags.FFlagGamepadNavigationDialogHideInVR)

local _GamepadNavigationDialogShowCounter = React.PureComponent:extend("GamepadNavigationDialogShowCounter")

local function shouldShowBasedOnCountInAppStorage(appStorageKey, maxShownCount): (boolean, string)
	local item = AppStorageService:GetItem(appStorageKey)
	local userId = AppStorageService:GetItem("UserId")
	local success, result = pcall(function()
		return HttpService:JSONDecode(item)
	end)
	if not success or type(result) ~= "table" then
		result = {}
	end
	local v = result[userId]
	if type(v) ~= "number" then
		v = 0
	end
	result[userId] = v + 1
	return v < maxShownCount, HttpService:JSONEncode(result)
end

local function GamepadNavigationDialogTextButton(props)
	React.useEffect(function()
		return props.onCleanup
	end, {})

	return React.createElement("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		[React.Event.Activated] = props.onDismissed,
	}, {
		GamepadNavigationDialog = React.createElement(GamepadNavigationDialog, {
			selectButtonDismissesGamepadNavigationDialog = props.selectButtonDismissesGamepadNavigationDialog,
			onDismissed = props.onDismissed,
		}),
	})
end

local function GamepadNavigationDialogShowCounter(props)
	if not props.isGamepadNavigationDialogEnabled or not props.isGamepadNavigationDialogOpen then
		return nil
	end

	if FFlagGamepadNavigationDialogHideInVR and VRService ~= nil and VRService.VREnabled then
		return nil
	end

	local success, result = shouldShowBasedOnCountInAppStorage(props.appStorageKey, props.maxShownCount)
	if not success then
		return nil
	end

	return React.createElement(GamepadNavigationDialogTextButton, {
		selectButtonDismissesGamepadNavigationDialog = props.selectButtonDismissesGamepadNavigationDialog,
		onDismissed = function()
			props.SetGamepadNavigationDialogOpen(false)
		end,
		onCleanup = function()
			AppStorageService:SetItem(props.appStorageKey, result)
			AppStorageService:Flush()
		end,
	})
end

return GamepadNavigationDialogShowCounter