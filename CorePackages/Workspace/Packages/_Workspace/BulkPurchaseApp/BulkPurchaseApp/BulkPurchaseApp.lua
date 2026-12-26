local GuiService = game:GetService("GuiService")

local bulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = bulkPurchaseApp.Parent
local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local BulkPurchasePromptStateEnum = require(bulkPurchaseApp.Enums.BulkPurchasePromptStateEnum)

local BulkPurchaseErrorContainer = require(bulkPurchaseApp.Features.BulkPurchaseError.BulkPurchaseErrorContainer)
local BulkPurchaseSuccessContainer = require(bulkPurchaseApp.Features.BulkPurchaseSuccess.BulkPurchaseSuccessContainer)

local BulkPurchasePartialSuccessContainer = require(bulkPurchaseApp.Features.BulkPurchasePartialSuccess.BulkPurchasePartialSuccessContainer)
local BulkPurchaseRequestContainer = require(bulkPurchaseApp.Features.BulkPurchaseRequest.BulkPurchaseRequestContainer)
local ScreenSizeContext = require(parent.EconomyCommonCoreScriptHooks).ScreenSizeContext
local useBulkPurchaseRequestListenerEffect = require(bulkPurchaseApp.Hooks.useBulkPurchaseRequestListenerEffect)
local useFocusNavigationSurface = require(parent.EconomyCommonCoreScriptHooks).useFocusNavigationSurface
local FocusNavigationModalSurface = require(parent.EconomyCommonCoreScriptHooks).FocusNavigationModalSurface
local selectPromptState = require(bulkPurchaseApp.Store.Selectors.selectPromptState)
local defineFastFlag = game:DefineFastFlag("FixBulkPurchaseInputPerf", false)

local function BulkPurchaseApp()
	local state, setState = React.useState(Vector2.new(0, 0))
	local result = useSelector(selectPromptState)

	local focusNavigationSurface
	if defineFastFlag then
		focusNavigationSurface = nil
	else
		focusNavigationSurface = useFocusNavigationSurface({
			selectionGroupName = "BulkPurchaseApp",
			focusNavigableSurfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		})
	end

	useBulkPurchaseRequestListenerEffect()

	React.useEffect(function()
		if result == BulkPurchasePromptStateEnum.None then
			GuiService.SelectedCoreObject = nil
		end
	end, { result })

	return React.createElement(
		ScreenSizeContext.Provider,
		{ value = state },
		React.createElement("ScreenGui", {
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
			ScreenInsets = Enum.ScreenInsets.None,
		}, {
			FocusNavigationEffects = if defineFastFlag
				then (if result ~= BulkPurchasePromptStateEnum.None then React.createElement(
					FocusNavigationModalSurface,
					{ selectionGroupName = "BulkPurchaseApp" },
					{
						Error = if result == BulkPurchasePromptStateEnum.Error
							then React.createElement(BulkPurchaseErrorContainer)
							else nil,

						Success = if result == BulkPurchasePromptStateEnum.Success
							then React.createElement(BulkPurchaseSuccessContainer)
							else nil,

						Request = if result == BulkPurchasePromptStateEnum.Request
							then React.createElement(BulkPurchaseRequestContainer)
							else nil,

						PartialSuccess = if result == BulkPurchasePromptStateEnum.PartialSuccess
							then React.createElement(BulkPurchasePartialSuccessContainer)
							else nil,
					}
				) else nil)
				else React.createElement("Frame", {
					ref = if result ~= BulkPurchasePromptStateEnum.None then focusNavigationSurface else nil,
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
					SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
					SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
					SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
				}, {
					Error = if result == BulkPurchasePromptStateEnum.Error
						then React.createElement(BulkPurchaseErrorContainer)
						else nil,

					Success = if result == BulkPurchasePromptStateEnum.Success
						then React.createElement(BulkPurchaseSuccessContainer)
						else nil,

					Request = if result == BulkPurchasePromptStateEnum.Request
						then React.createElement(BulkPurchaseRequestContainer)
						else nil,

					PartialSuccess = if result == BulkPurchasePromptStateEnum.PartialSuccess
						then React.createElement(BulkPurchasePartialSuccessContainer)
						else nil,
				}),
		})
	)
end

return BulkPurchaseApp