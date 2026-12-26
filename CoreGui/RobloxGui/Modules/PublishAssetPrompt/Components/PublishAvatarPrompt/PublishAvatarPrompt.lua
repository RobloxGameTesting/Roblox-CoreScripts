local CorePackages = game:GetService("CorePackages")
local PublishAssetPrompt = script:FindFirstAncestor("PublishAssetPrompt")
local FFlagUseSignalsForPublishAssetPrompt = require(PublishAssetPrompt.Flags.FFlagUseSignalsForPublishAssetPrompt)
local connectIECPromptWrapper = require(PublishAssetPrompt.connectIECPromptWrapper)
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local AvatarPartGrid = require(script.Parent.AvatarParts.AvatarPartGrid)
local UIBlox = require(CorePackages.Packages.UIBlox)
local withStyle = UIBlox.Style.withStyle
local mutedError = require(CorePackages.Workspace.Packages.Loggers).mutedError

local Package = script.Parent.Parent
local BasePublishPrompt = require(Package.BasePublishPrompt)
local ObjectViewport = require(Package.Common.ObjectViewport)
local LabeledTextBox = require(Package.Common.LabeledTextBox)
local PublishInfoList = require(Package.Common.PublishInfoList)
local PurchasePrompt = require(CorePackages.Workspace.Packages.PurchasePrompt)
local PublishAssetAnalytics = PurchasePrompt.PublishAssetAnalytics

local Actions = script.Parent.Parent.Parent.Actions
local SetPromptVisibility = require(Actions.SetPromptVisibility)

local udim = UDim.new(0, 20)

local PublishAvatarPrompt = Roact.PureComponent:extend("PublishAvatarPrompt")

PublishAvatarPrompt.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	humanoidModel = t.optional(t.instanceOf("Model")),

	guid = t.any,
	scopes = t.any,
	priceInRobux = if FFlagUseSignalsForPublishAssetPrompt then t.optional(t.number) else nil,

	SetPromptVisibility = t.callback,
})

function PublishAvatarPrompt:init()
	local localPlayer = Players.LocalPlayer

	assert(localPlayer, "LocalPlayer must not be nil")

	self:setState({
		showingPreviewView = false,

		name = localPlayer.Name .. "'s Body",
		isNameValid = true,
		description = localPlayer.Name .. "'s Body",
		isDescValid = true,
		showTopScrim = false,
		purchasePromptReady = true,
	})
	function self.openPreviewView()
		PublishAssetAnalytics.sendButtonClicked(
			PublishAssetAnalytics.Section.BuyCreationPage,
			PublishAssetAnalytics.Element.Expand
		)
		self:setState({ showingPreviewView = true })
	end
	function self.closePreviewView()
		self:setState({ showingPreviewView = false })
	end

	function self.canSubmit()
		return self.state.isNameValid
			and self.state.isDescValid
			and self.props.humanoidModel ~= nil
			and self.state.purchasePromptReady
	end

	function self.onSubmit()
		PublishAssetAnalytics.sendButtonClicked(
			PublishAssetAnalytics.Section.BuyCreationPage,
			PublishAssetAnalytics.Element.Buy
		)

		local v = {}
		v.name = self.state.name
		v.description = self.state.description

		if PurchasePrompt.initiateAvatarCreationFeePurchase then
			PurchasePrompt.initiateAvatarCreationFeePurchase(
				v,
				self.props.guid,
				self.props.humanoidModel,
				self.props.priceInRobux
			)
		else
			mutedError("PurchasePrompt.initiateAvatarCreationFeePurchase is not available")
		end
	end

	function self.onNameUpdated(name, isNameValid)
		self:setState({
			name = name,
			isNameValid = isNameValid,
		})

		if not self.sentNameFieldTouched then
			self.sentNameFieldTouched = true
			PublishAssetAnalytics.sendFieldTouched(
				PublishAssetAnalytics.Section.BuyCreationPage,
				PublishAssetAnalytics.Element.Name
			)
		end
	end

	function self.onDescriptionUpdated(description, isDescValid)
		self:setState({
			description = description,
			isDescValid = isDescValid,
		})

		if not self.sentDescriptionFieldTouched then
			self.sentDescriptionFieldTouched = true
			PublishAssetAnalytics.sendFieldTouched(
				PublishAssetAnalytics.Section.BuyCreationPage,
				PublishAssetAnalytics.Element.Description
			)
		end
	end

	function self.onWindowStateChanged(p)
		local hasCompletedPurchase = p.hasCompletedPurchase
		local isShown = p.isShown

		if hasCompletedPurchase and not isShown then
			self.props.SetPromptVisibility(false)
		else
			self:setState({ showTopScrim = isShown })
			if isShown then
				self:setState({ purchasePromptReady = false })
			end
		end
	end

	function self.onPromptStateSetToNone()
		self:setState({ purchasePromptReady = true })
	end
end

function PublishAvatarPrompt:didMount()
	self.sentNameFieldTouched = false
	self.sentDescriptionFieldTouched = false

	local windowStateChangedEvent = PurchasePrompt.windowStateChangedEvent
	local promptStateSetToNoneEvent = PurchasePrompt.promptStateSetToNoneEvent

	if windowStateChangedEvent and promptStateSetToNoneEvent then
		self.windowStateChangedConnection = windowStateChangedEvent:Connect(self.onWindowStateChanged)
		self.promptStateSetToNoneConnection = promptStateSetToNoneEvent:Connect(self.onPromptStateSetToNone)
	else
		mutedError(
			"PurchasePrompt.windowStateChangedEvent or PurchasePrompt.promptStateSetToNoneEvent is not available"
		)
	end

	PublishAssetAnalytics.sendPageLoad(PublishAssetAnalytics.Section.BuyCreationPage)
end

function PublishAvatarPrompt:willUnmount()
	if self.windowStateChangedConnection then
		self.windowStateChangedConnection:Disconnect()
	else
		mutedError("windowStateChangedConnection was not established")
	end

	if self.promptStateSetToNoneConnection then
		self.promptStateSetToNoneConnection:Disconnect()
	else
		mutedError("promptStateSetToNoneConnection was not established")
	end
end

function PublishAvatarPrompt:renderPromptBody()
	local isLoading = self.props.humanoidModel == nil
	return withStyle(function(_)
		return Roact.createFragment({
			UIListLayout = Roact.createElement("UIListLayout", {
				Padding = udim,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
			}),
			UIPadding = Roact.createElement("UIPadding", {
				PaddingBottom = udim,
				PaddingTop = udim,
			}),
			EmbeddedPreview = Roact.createElement(ObjectViewport, {
				openPreviewView = self.openPreviewView,
				model = self.props.humanoidModel,
				isLoading = isLoading,
				useFullBodyCameraSettings = true,
				fieldOfView = 30,
				LayoutOrder = 1,
				isHumanoidModel = true,
			}),
			DescriptionInput = Roact.createElement(LabeledTextBox, {
				LayoutOrder = 2,
				labelText = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Description"),
				centerText = false,
				defaultText = self.state.description,
				maxLength = 1000,
				onTextUpdated = self.onDescriptionUpdated,
				textBoxHeight = 104,
				invalidInputText = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.InvalidDescription"),
			}),
			InfoList = Roact.createElement(PublishInfoList, {
				typeName = RobloxTranslator:FormatByKey("Feature.Catalog.Label.Body"),
				LayoutOrder = 3,
			}),
			AvatarPartGrid = Roact.createElement(AvatarPartGrid, {
				humanoidModel = self.props.humanoidModel,
				name = self.state.name,
				LayoutOrder = 4,
				screenSize = self.props.screenSize,
			}),
		})
	end)
end

function PublishAvatarPrompt:render()
	assert(Players, "Players must not be nil")
	return Roact.createElement(BasePublishPrompt, {
		promptBody = self:renderPromptBody(),
		screenSize = self.props.screenSize,
		showingPreviewView = self.state.showingPreviewView,
		closePreviewView = self.closePreviewView,
		asset = self.props.humanoidModel,
		nameLabel = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.BodyName"),
		defaultName = self.state.name,
		titleText = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.BuyCreation"),
		onNameUpdated = self.onNameUpdated,
		canSubmit = self.canSubmit,
		onSubmit = self.onSubmit,
		delayInputSeconds = 3,
		priceInRobux = self.props.priceInRobux,
		showTopScrim = self.state.showTopScrim,
	})
end

local function mapStateToProps(props)
	return {
		humanoidModel = props.promptRequest.promptInfo.humanoidModel,
		guid = props.promptRequest.promptInfo.guid,
		scopes = props.promptRequest.promptInfo.scopes,
		priceInRobux = props.promptRequest.promptInfo.priceInRobux,
	}
end

local function mapDispatchToProps(callback)
	return {
		SetPromptVisibility = function(promptVisibility)
			callback(SetPromptVisibility(promptVisibility))
		end,
	}
end

local function mapSignalsToProps(data, p)
	return {
		humanoidModel = data.getHumanoidModel(p),
		guid = data.getGuid(p),
		scopes = data.getScopes(p),
		priceInRobux = data.getPriceInRobux(p),
		SetPromptVisibility = data.setPromptVisibility,
	}
end

if FFlagUseSignalsForPublishAssetPrompt then
	return (connectIECPromptWrapper(mapSignalsToProps)(PublishAvatarPrompt))
end
return (RoactRodux.connect(mapStateToProps, mapDispatchToProps)(PublishAvatarPrompt))