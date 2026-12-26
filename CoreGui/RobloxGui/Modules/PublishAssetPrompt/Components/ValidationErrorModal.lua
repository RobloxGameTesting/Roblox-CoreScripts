local CorePackages = game:GetService("CorePackages")

local UIBlox = require(CorePackages.Packages.UIBlox)
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local Overlay = UIBlox.App.Dialog.Overlay
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local Images = UIBlox.App.ImageSet.Images
local iconscontrolskeysxboxA = Images["icons/controls/keys/xboxA"]
local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local useIsGamepad = RoactUtils.Hooks.useIsGamepad
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local React = require(CorePackages.Packages.React)

local parent = script.Parent
local parent2 = parent.Parent
local CloseOpenPrompt = require(parent2.Actions.CloseOpenPrompt)

local FFlagUseSignalsForPublishAssetPrompt = require(parent2.Flags.FFlagUseSignalsForPublishAssetPrompt)

local GetIECPublishPromptStore =
	if FFlagUseSignalsForPublishAssetPrompt then require(parent2.Stores.GetIECPublishPromptStore) else nil

local function ValidationErrorModal(p)
	local isGamepad = useIsGamepad()

	local dispatch
	if not FFlagUseSignalsForPublishAssetPrompt then
		dispatch = useDispatch()
	end
	local function onActivated()
		if FFlagUseSignalsForPublishAssetPrompt then
			GetIECPublishPromptStore(false).closeOpenPrompt()
		else
			dispatch(CloseOpenPrompt())
		end
	end
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
	}, {
		Overlay = React.createElement(Overlay, {
			showGradient = false,
			ZIndex = 3,
		}),
		InteractiveAlertWrapper = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 4,
		}, {
			InteractiveAlert = React.createElement(InteractiveAlert, {
				title = "Something Went Wrong",
				bodyText = "Your creation could not be created due to an error. A report has been sent to the developer of this experience.",

				screenSize = p.screenSize,
				buttonStackInfo = {
					buttons = {
						{
							buttonType = ButtonType.PrimarySystem,
							props = {
								onActivated = onActivated,
								text = RobloxTranslator:FormatByKey("InGame.CommonUI.Button.Ok"),
								inputIcon = isGamepad and iconscontrolskeysxboxA or nil,
							},
						},
					},
				},
			}),
		}),
	})
end

return ValidationErrorModal