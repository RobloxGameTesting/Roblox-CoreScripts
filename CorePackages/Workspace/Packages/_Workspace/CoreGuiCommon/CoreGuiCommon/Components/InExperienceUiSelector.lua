local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")

local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent

local Chrome = require(parent.Chrome)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useLocalization = Localization.Hooks.useLocalization

local FocusOnChrome = Chrome.FocusUtils.FocusOnChrome

local FFlagUseSelectModeToggleLabel = require(CoreGuiCommon.Flags).FFlagUseSelectModeToggleLabel

local Stores = require(CoreGuiCommon.Stores)
local GetUiSelectorSignalStore = Stores.GetUiSelectorSignalStore

local BaseMenu = Foundation.UNSTABLE.BaseMenu
local InputSize = Foundation.Enums.InputSize

local function InExperienceUiSelector(_)
	local signalState = SignalsReact.useSignalState(GetUiSelectorSignalStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getVisibility)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local localization = useLocalization({
		robloxMenu = "CoreScripts.InGameMenu.Controls.RobloxMenu",
		uiNavToggle = FFlagUseSelectModeToggleLabel and "Feature.Accessibility.Menu.SelectModeToggle"
			or "CoreScripts.InGameMenu.GameSettings.UINavToggle",
	})

	React.useEffect(function()
		if signalState2 and ref2.current then
			GuiService.SelectedCoreObject = ref2.current
		elseif not signalState2 then
			GuiService.SelectedCoreObject = nil
		end
	end, { signalState2 })

	local items = React.useMemo(function()
		return {
			{
				id = "RobloxMenu",
				text = localization.robloxMenu,
				ref = ref2,
				onActivated = function()
					signalState.setVisibility(false)
					FocusOnChrome()
				end,
			},
			{
				id = "UiNavigationMode",
				text = localization.uiNavToggle,
				onActivated = function()
					signalState.setVisibility(false)
					GuiService.SelectedCoreObject = nil
					pcall(function()
						GamepadService:AutoSelectGui()
					end)
				end,
			},
		}
	end, { signalState, localization })

	if signalState2 then
		return (React.createElement(Foundation.View, {
			tag = "position-center-center anchor-center-center auto-xy radius-medium bg-surface-200",
			ref = ref,
			selectionGroup = {
				SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
				SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			},
			testId = "in-experience-ui-selector",
		}, {
			Menu = React.createElement(BaseMenu.Root, {
				items = items,
				size = InputSize.Medium,
				radius = Foundation.Enums.Radius.Medium,
			}),
		}))
	end
	return nil
end

return InExperienceUiSelector