local CorePackages = game:GetService("CorePackages")
local PublishAssetPrompt = script:FindFirstAncestor("PublishAssetPrompt")
local FFlagUseSignalsForPublishAssetPrompt = require(PublishAssetPrompt.Flags.FFlagUseSignalsForPublishAssetPrompt)
local connectIECPromptWrapper = require(PublishAssetPrompt.connectIECPromptWrapper)
local UserInputService = game:GetService("UserInputService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)
local t = require(CorePackages.Packages.t)
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection
local InputType = require(CorePackages.Workspace.Packages.InputType)
local getInputGroup = require(CorePackages.Workspace.Packages.InputType).getInputGroup

local parent = script.Parent
local PromptType = require(parent.Parent.PromptType)
local PublishAssetPromptSingleStep = require(parent.PublishAssetPromptSingleStep)
local PublishAvatarPrompt = require(parent.PublishAvatarPrompt.PublishAvatarPrompt)
local PublishAvatarAssetPrompt = require(parent.PublishAvatarAssetPrompt.PublishAvatarAssetPrompt)
local PublishMakeupLookPrompt = require(parent.PublishMakeupLookPrompt.PublishMakeupLookPrompt)
local ResultModal = require(parent.ResultModal)

local UIBlox = require(CorePackages.Packages.UIBlox)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local ReactFocusNavigation = require(CorePackages.Packages.ReactFocusNavigation)

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local PublishAssetPromptApp = Roact.PureComponent:extend("PublishAssetPromptApp")

PublishAssetPromptApp.validateProps = t.strictInterface({
	assetType = t.optional(t.enum(Enum.AssetType)),
	assetInstance = t.optional(t.Instance),
	promptType = if FFlagUseSignalsForPublishAssetPrompt then t.optional(t.string) else nil,
	resultModalType = if FFlagUseSignalsForPublishAssetPrompt then t.optional(t.EnumItem) else nil,
})

local function isGamepadInput(input): boolean -- 1 equivalent call inferred from this helper
	local inputGroup = getInputGroup(input)
	return inputGroup == InputType.InputTypeConstants.Gamepad
end

function PublishAssetPromptApp:init()
	self:setState({ screenSize = Vector2.new(0, 0) })

	function self.absoluteSizeChanged(guiObject)
		if self.state.screenSize ~= guiObject.AbsoluteSize then
			self:setState({ screenSize = guiObject.AbsoluteSize })
		end
	end

	self.selectedCoreGuiObject = nil
	self.selectedGuiObject = nil
end

function PublishAssetPromptApp:render()
	local prompt

	if self.props.resultModalType then
		prompt = Roact.createElement(ResultModal, { screenSize = self.state.screenSize })
	elseif self.props.assetInstance then
		if self.props.promptType == PromptType.PublishAssetSingleStep then
			prompt = Roact.createElement(PublishAssetPromptSingleStep, {
				screenSize = self.state.screenSize,
			})
		end
	elseif self.props.promptType == PromptType.PublishAvatar then
		prompt = Roact.createElement(PublishAvatarPrompt, { screenSize = self.state.screenSize })
	elseif self.props.promptType == PromptType.PublishAvatarAsset then
		prompt = Roact.createElement(PublishAvatarAssetPrompt, {
			screenSize = self.state.screenSize,
		})
	elseif self.props.promptType == PromptType.PublishMakeupLook then
		prompt = Roact.createElement(PublishMakeupLookPrompt, { screenSize = self.state.screenSize })
	end

	if prompt == nil then
		return nil
	end
	return (Roact.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		AutoLocalize = false,
		DisplayOrder = -1,

		[Roact.Change.AbsoluteSize] = self.absoluteSizeChanged,
	}, {
		LastInputTypeConnection = Roact.createElement(ExternalEventConnection, {
			event = UserInputService.LastInputTypeChanged,
			callback = function(p)
				self:setState({ isGamepad = isGamepadInput(p) }) -- inferred equivalent call
			end,
		}),

		PromptFrame = Roact.createElement(RoactGamepad.Focusable.Frame, {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			CursorProvider = Roact.createElement(SelectionCursorProvider, {}, {
				FocusNavigationProvider = Roact.createElement(
					ReactFocusNavigation.FocusNavigationContext.Provider,
					{ value = focusNavigationService },
					{
						FocusNavigationRegistryProvider = Roact.createElement(Provider, nil, {
							FocusNavigationCoreScriptsWrapper = Roact.createElement(FocusRoot, {
								surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.RouterView,
								isIsolated = true,
								isAutoFocusRoot = true,
							}, { Prompt = prompt }),
						}),
					}
				),
			}),
		}),
	}))
end

local function mapStateToProps(props)
	return {
		resultModalType = props.promptRequest.resultModalType,
		promptType = props.promptRequest.promptInfo.promptType,
		assetInstance = props.promptRequest.promptInfo.assetInstance,
		assetType = props.promptRequest.promptInfo.assetType,
	}
end

local function mapSignalsToProps(data, p)
	return {
		resultModalType = data.getResultModalType(p),
		promptType = data.getPromptType(p),
		assetInstance = data.getAssetInstance(p),
		assetType = data.getAssetType(p),
	}
end

if FFlagUseSignalsForPublishAssetPrompt then
	return (connectIECPromptWrapper(mapSignalsToProps)(PublishAssetPromptApp))
end
return (RoactRodux.connect(mapStateToProps)(PublishAssetPromptApp))