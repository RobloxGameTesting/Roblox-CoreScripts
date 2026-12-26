local CoreGui = game:GetService("CoreGui")

local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactRoblox = require(parent2.ReactRoblox)
local Foundation = require(parent2.Foundation)
local FocusNavigationUtils = require(parent2.FocusNavigationUtils)
local ReactFocusNavigation = require(parent2.ReactFocusNavigation)

local LeaveRobloxDialog = require(parent.LeaveRobloxDialog)
local Provider = FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider

local currentTree

local function unmount(p): boolean -- 2 equivalent calls inferred from this helper
	if currentTree ~= p then
		return false
	end
	currentTree = nil
	p.dispose()
	return true
end

local function hide() -- 1 equivalent call inferred from this helper
	local tree = currentTree
	if tree and unmount(tree) then -- inferred equivalent call
		tree.onCancel()
	end
end

local function show(callback, onCancel)
	hide() -- inferred equivalent call

	local accountSettingsLeaveRoblox = Instance.new("Folder")
	accountSettingsLeaveRoblox.Name = "AccountSettingsLeaveRoblox"
	accountSettingsLeaveRoblox.Parent = CoreGui

	local root = ReactRoblox.createRoot(accountSettingsLeaveRoblox)

	local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	local tree = {
		dispose = function()
			root:unmount()
			focusNavigationService:teardown()
			accountSettingsLeaveRoblox:Destroy()
		end,
		onCancel = onCancel,
	}
	currentTree = tree

	local function answer(callback) -- 2 equivalent calls inferred from this helper
		task.defer(function()
			if unmount(tree) then -- inferred equivalent call
				callback()
			end
		end)
	end

	root:render(React.createElement(Foundation.FoundationProvider, {
		colorMode = Foundation.Enums.ColorMode.Dark,
	}, {
		FocusNavigationProvider = React.createElement(
			ReactFocusNavigation.FocusNavigationContext.Provider,
			{ value = focusNavigationService },
			{
				FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
					LeaveRobloxDialog = React.createElement(LeaveRobloxDialog, {
						onContinue = function()
							answer(callback) -- inferred equivalent call
						end,
						onCancel = function()
							answer(onCancel) -- inferred equivalent call
						end,
					}),
				}),
			}
		),
	}))
end

return {
	show = show,
	hide = hide,
}