local CorePackages = game:GetService("CorePackages")
local PublishAssetPrompt = script:FindFirstAncestor("PublishAssetPrompt")
local FFlagUseSignalsForPublishAssetPrompt = require(PublishAssetPrompt.Flags.FFlagUseSignalsForPublishAssetPrompt)
local connectIECPromptWrapper = require(PublishAssetPrompt.connectIECPromptWrapper)
local UserInputService = game:GetService("UserInputService")

local UIBlox = require(CorePackages.Packages.UIBlox)
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local Images = UIBlox.App.ImageSet.Images
local iconscontrolskeysxboxA = Images["icons/controls/keys/xboxA"]

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local InputType = require(CorePackages.Workspace.Packages.InputType)
local getInputGroup = require(CorePackages.Workspace.Packages.InputType).getInputGroup

local parent = script.Parent
local parent2 = parent.Parent
local CloseResultModal = require(parent2.Thunks.CloseResultModal)

local enableImagePublish = game:GetEngineFeature("EnableImagePublish")

local result = if enableImagePublish then Enum.PromptCreatePlatformContentResult else Enum.PromptPublishAssetResult

local ResultModal = Roact.PureComponent:extend("ResultModal")

ResultModal.validateProps = t.strictInterface({
	screenSize = t.Vector2,

	resultModalType = t.enum(result),

	closeResultModal = t.callback,
})

local function isGamepadInput(lastInputType): boolean -- 1 equivalent call inferred from this helper
	local inputGroup = getInputGroup(lastInputType)
	return inputGroup == InputType.InputTypeConstants.Gamepad
end

function ResultModal:init()
	self:setState({
		isGamepad = isGamepadInput(UserInputService:GetLastInputType()), -- inferred equivalent call
	})
end

function ResultModal:getLocalizedStringForResultPrompt(resultModalType)
	if resultModalType == result.Success then
		return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.PublishSuccessMessage")
	elseif resultModalType == result.UploadFailed then
		return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.PublishFailed")
	elseif resultModalType == result.NoUserInput then
		return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.NoUserInput")
	end

	return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.UndefinedError", {
		RESULT_TYPE = tostring(resultModalType),
	})
end

function ResultModal:getLocalizedTitleForResultPrompt(resultModalType)
	if resultModalType == result.Success then
		return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.PublishSuccessTitle")
	end
	return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.PublishFailedTitle")
end

function ResultModal:render()
	return Roact.createElement(InteractiveAlert, {
		title = self:getLocalizedTitleForResultPrompt(self.props.resultModalType),
		bodyText = self:getLocalizedStringForResultPrompt(self.props.resultModalType),
		screenSize = self.props.screenSize,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = self.props.closeResultModal,
						text = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.ResultModalOk"),
						inputIcon = self.state.isGamepad and iconscontrolskeysxboxA or nil,
					},
				},
			},
		},
	})
end

local function mapStateToProps(props)
	return { resultModalType = props.promptRequest.resultModalType }
end

local function mapDispatchToProps(callback)
	return {
		closeResultModal = function()
			return callback(CloseResultModal)
		end,
	}
end

local function mapSignalsToProps(props, p)
	return {
		resultModalType = props.getResultModalType(p),
		closeResultModal = props.closeResultModal,
	}
end

if FFlagUseSignalsForPublishAssetPrompt then
	return (connectIECPromptWrapper(mapSignalsToProps)(ResultModal))
end
return (RoactRodux.connect(mapStateToProps, mapDispatchToProps)(ResultModal))