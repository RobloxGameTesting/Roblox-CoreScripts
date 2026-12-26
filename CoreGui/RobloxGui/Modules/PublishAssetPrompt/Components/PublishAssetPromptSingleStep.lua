local CorePackages = game:GetService("CorePackages")
local PublishAssetPrompt = script:FindFirstAncestor("PublishAssetPrompt")
local FFlagUseSignalsForPublishAssetPrompt = require(PublishAssetPrompt.Flags.FFlagUseSignalsForPublishAssetPrompt)
local connectIECPromptWrapper = require(PublishAssetPrompt.connectIECPromptWrapper)
local ExperienceAuthService = game:GetService("ExperienceAuthService")
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)

local LocalPlayer = Players.LocalPlayer

local NameTextBox = require(script.Parent.Common.NameTextBox)
local AssetDescriptionTextBox = require(script.Parent.AssetDescriptionTextBox)
local ImagePreview = require(script.Parent.ImagePreview)
local ObjectViewport = require(script.Parent.ObjectViewport)
local CloseOpenPrompt = require(script.Parent.Parent.Actions.CloseOpenPrompt)

local assetTypeSet = {
	[Enum.AssetType.TShirtAccessory] = true,
	[Enum.AssetType.ShirtAccessory] = true,
	[Enum.AssetType.PantsAccessory] = true,
	[Enum.AssetType.JacketAccessory] = true,
	[Enum.AssetType.SweaterAccessory] = true,
	[Enum.AssetType.ShortsAccessory] = true,
	[Enum.AssetType.LeftShoeAccessory] = true,
	[Enum.AssetType.RightShoeAccessory] = true,
	[Enum.AssetType.DressSkirtAccessory] = true,
	[Enum.AssetType.HairAccessory] = true,
}

local defineFastFlag = game:DefineFastFlag("SendConsentDeniedOnCancel", false)
local enableImagePublish = game:GetEngineFeature("EnableImagePublish")

local PublishAssetPromptSingleStep = Roact.PureComponent:extend("PublishAssetPromptSingleStep")

PublishAssetPromptSingleStep.validateProps = t.strictInterface({
	screenSize = t.Vector2,

	assetInstance = t.Instance,
	assetType = t.enum(Enum.AssetType),
	guid = t.any,
	scopes = t.any,

	closePrompt = t.callback,
})

function PublishAssetPromptSingleStep:getDefaultText()
	if self.props.assetType == Enum.AssetType.Model then
		return RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.PackagesDefaultName", {
			RBX_NAME = LocalPlayer and LocalPlayer.Name or "",
		})
	end
	return ""
end

function PublishAssetPromptSingleStep:init()
	self.assetName = self:getDefaultText()
	self.assetDescription = self:getDefaultText()

	self.defaultName = self.assetName

	self:setState({
		isPublishNameValid = string.match(self.assetName, "^%s*$") == nil,
	})

	function self.closePrompt()
		self.props.closePrompt()
	end

	function self.denyAndClose()
		ExperienceAuthService:ScopeCheckUIComplete(
			self.props.guid,
			self.props.scopes,
			Enum.ScopeCheckResult.ConsentDenied,
			{}
		)
		self.closePrompt()
	end

	function self.confirmAndUpload()
		local isPublishNameValid = self.state.isPublishNameValid
		if not isPublishNameValid then
			return
		end

		local v = ({})
		v.assetName = self.assetName
		v.assetDescription = self.assetDescription

		ExperienceAuthService:ScopeCheckUIComplete(
			self.props.guid,
			self.props.scopes,
			Enum.ScopeCheckResult.ConsentAccepted,
			v
		)
		self.closePrompt()
	end

	function self.onAssetNameUpdated(assetName, isPublishNameValid)
		if isPublishNameValid then
			self.assetName = assetName
		end
		self:setState({ isPublishNameValid = isPublishNameValid })
	end

	function self.onAssetDescriptionUpdated(assetDescription)
		self.assetDescription = assetDescription
	end

	self.nameTextBoxRef = Roact.createRef()
	self.descriptionTextBoxRef = Roact.createRef()
end

function PublishAssetPromptSingleStep:renderMiddle(localizedStrings)
	return withStyle(function(p)
		local theme = p.Theme

		local isDecal = enableImagePublish
			and self.props.assetType == Enum.AssetType.Image
			and self.props.assetInstance:IsA("Decal")

		return Roact.createElement(RoactGamepad.Focusable.Frame, {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 150),
			defaultChild = self.nameTextBoxRef,
			[Roact.Ref] = self.middleContentRef,
		}, {
			UISizeConstraint = Roact.createElement("UISizeConstraint", {
				MinSize = Vector2.new(200, 200),
			}),
			TopSection = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, -50),
				BackgroundTransparency = 1,
			}, {
				ViewportParent = Roact.createElement("Frame", {
					Size = UDim2.new(0.4, 0, 1, 0),
					BackgroundTransparency = 1,
				}, {
					ImagePreview = if isDecal
						then Roact.createElement(ImagePreview, {
							imageContent = self.props.assetInstance.TextureContent,
							autoRotateSeconds = 6,
						})
						else nil,

					ObjectViewport = not isDecal
						and Roact.createElement(ObjectViewport, { model = self.props.assetInstance })
						or nil,
				}),

				NameDescriptionFields = Roact.createElement("Frame", {
					Size = UDim2.new(0.6, -10, 1, 0),
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					BackgroundTransparency = 1,
				}, {
					NameLabel = Roact.createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 15),
						FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
						Text = localizedStrings.name,
						TextSize = 12,
						TextColor3 = theme.TextDefault.Color,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					NameInput = Roact.createElement(NameTextBox, {
						Size = UDim2.new(1, 0, 0, 30),
						Position = UDim2.new(0, 0, 0, 15),
						onNameUpdated = self.onAssetNameUpdated,
						nameTextBoxRef = self.nameTextBoxRef,
						NextSelectionDown = self.descriptionTextBoxRef,
						defaultName = self.defaultName,
					}),

					DescriptionLabel = Roact.createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 15),
						Position = UDim2.new(0, 0, 0, 60),
						FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
						TextSize = 12,
						Text = localizedStrings.description,
						TextColor3 = theme.TextDefault.Color,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					DescriptionInput = Roact.createElement(AssetDescriptionTextBox, {
						Size = UDim2.new(1, 0, 0, 80),
						Position = UDim2.new(0, 0, 0, 75),
						onAssetDescriptionUpdated = self.onAssetDescriptionUpdated,
						descriptionTextBoxRef = self.descriptionTextBoxRef,
						NextSelectionUp = self.nameTextBoxRef,
						defaultDescription = self.assetDescription,
					}),
				}),
			}),
			Disclaimer = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 50),
				TextYAlignment = Enum.TextYAlignment.Center,
				Text = localizedStrings.disclaimer,
				FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
				TextSize = 12,
				TextColor3 = theme.TextEmphasis.Color,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				TextWrapped = true,
			}),
		})
	end)
end

function PublishAssetPromptSingleStep:renderAlertLocalized(localizedStrings)
	local element = Roact.createElement(InteractiveAlert, {
		title = localizedStrings.title,
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = if defineFastFlag then self.denyAndClose else self.closePrompt,
						text = localizedStrings.cancel,
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = self.confirmAndUpload,
						text = localizedStrings.submit,
						isDelayedInput = true,
						enableInputDelayed = true,
						delayInputSeconds = 6,
						isDisabled = not self.state.isPublishNameValid,
					},
					isDefaultChild = false,
				},
			},
		},
		middleContent = function()
			return self:renderMiddle(localizedStrings)
		end,
		screenSize = self.props.screenSize,
		defaultChildRef = self.props.defaultChildRef,
		isMiddleContentFocusable = true,
	})

	return element
end

local function IsLayeredClothingType(assetType): boolean -- 1 equivalent call inferred from this helper
	return assetTypeSet[assetType] == true
end

local function GetLocalizedStringsForAssetType(assetType)
	local localizedStrings = ({})
	localizedStrings.name = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Name")
	localizedStrings.description = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Description")
	localizedStrings.invalidName = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.InvalidName")
	localizedStrings.invalidDescription = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.InvalidDescription")
	localizedStrings.cancel = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Cancel")
	localizedStrings.submit = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Submit")

	if IsLayeredClothingType(assetType) then -- inferred equivalent call
		localizedStrings.title = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.TitleTextClothing")
		localizedStrings.disclaimer = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.DisclaimerAvatar")
	elseif assetType == Enum.AssetType.EmoteAnimation then
		localizedStrings.title = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.TitleTextEmote")
		localizedStrings.disclaimer = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.DisclaimerEmote")
	elseif assetType == Enum.AssetType.Model then
		localizedStrings.title = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.TitleTextModel")
		localizedStrings.disclaimer = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.DisclaimerModel")
	elseif assetType == Enum.AssetType.Package then
		localizedStrings.title = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.TitleTextPackage")
		localizedStrings.disclaimer = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.DisclaimerModel")
	elseif assetType == Enum.AssetType.Image then
		localizedStrings.title = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.TitleTextImage")
		localizedStrings.disclaimer = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.DisclaimerImage")
	end

	return localizedStrings
end

function PublishAssetPromptSingleStep:render()
	local localizedStrings = GetLocalizedStringsForAssetType(self.props.assetType)
	return self:renderAlertLocalized(localizedStrings)
end

local function mapStateToProps(props)
	return {
		assetInstance = props.promptRequest.promptInfo.assetInstance,
		assetType = props.promptRequest.promptInfo.assetType,
		guid = props.promptRequest.promptInfo.guid,
		scopes = props.promptRequest.promptInfo.scopes,
	}
end

local function mapDispatchToProps(callback)
	return {
		closePrompt = function()
			return callback(CloseOpenPrompt())
		end,
	}
end

local function mapSignalsToProps(data, p)
	return {
		assetInstance = data.getAssetInstance(p),
		assetType = data.getAssetType(p),
		guid = data.getGuid(p),
		scopes = data.getScopes(p),
		closePrompt = data.closeOpenPrompt,
	}
end

if FFlagUseSignalsForPublishAssetPrompt then
	return (connectIECPromptWrapper(mapSignalsToProps)(PublishAssetPromptSingleStep))
end
return (RoactRodux.connect(mapStateToProps, mapDispatchToProps)(PublishAssetPromptSingleStep))