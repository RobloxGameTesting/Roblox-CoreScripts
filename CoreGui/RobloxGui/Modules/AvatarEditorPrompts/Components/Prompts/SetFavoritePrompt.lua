local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local LoadableImage = UIBlox.App.Loading.LoadableImage

local parent = script.Parent.Parent
local parent2 = parent.Parent

local PerformSetFavorite = require(parent2.Thunks.PerformSetFavorite)
local SignalSetFavoritePermissionDenied = require(parent2.Thunks.SignalSetFavoritePermissionDenied)

local defineFastFlag = game:DefineFastFlag("CloseFavoritePromptWithB", false)

local SetFavoritePrompt = Roact.PureComponent:extend("SetFavoritePrompt")

SetFavoritePrompt.validateProps = t.strictInterface({
	itemId = t.integer,
	itemType = t.enum(Enum.AvatarItemType),
	itemName = t.string,
	shouldFavorite = t.boolean,
	screenSize = t.Vector2,

	performSetFavorite = t.callback,
	signalSetFavoritePermissionDenied = t.callback,
})

function SetFavoritePrompt:init()
	function self.renderAlertMiddleContent()
		local text
		if self.props.itemType == Enum.AvatarItemType.Asset then
			text = "Asset"
		elseif self.props.itemType == Enum.AvatarItemType.Bundle then
			text = "BundleThumbnail"
		end

		local image = "rbxthumb://type=" .. text .. "&id=" .. self.props.itemId .. "&w=150&h=150"

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 150),
		}, {
			Thumnail = Roact.createElement(LoadableImage, {
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.fromOffset(150, 150),
				BackgroundTransparency = 1,
				Image = image,
				useShimmerAnimationWhileLoading = true,
				showFailedStateWhenLoadingFailed = true,
			}),
		})
	end

	if defineFastFlag then
		self.menuKey = "favorite_prompt_" .. self.props.itemId

		GuiService:SetMenuIsOpen(true, self.menuKey)
		ContextActionService:BindCoreAction(
			self.menuKey,
			function(_, userInputState, _)
				if userInputState ~= Enum.UserInputState.End then
					return Enum.ContextActionResult.Pass
				end
				self.props.signalSetFavoritePermissionDenied()
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Escape
		)
	end
end

function SetFavoritePrompt:willUnmount()
	if defineFastFlag then
		GuiService:SetMenuIsOpen(false, self.menuKey)
		ContextActionService:UnbindCoreAction(self.menuKey)
	end
end

function SetFavoritePrompt:render()
	local title, bodyText

	if self.props.shouldFavorite then
		title = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.FavouriteItemPromptTitle")
		bodyText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.FavouriteItemPromptText", {
			RBX_NAME = self.props.itemName,
		})
	else
		title = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.UnfavouriteItemPromptTitle")
		bodyText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.UnfavouriteItemPromptText", {
			RBX_NAME = self.props.itemName,
		})
	end

	return Roact.createElement(InteractiveAlert, {
		title = title,
		bodyText = bodyText,
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = self.props.signalSetFavoritePermissionDenied,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.FavouriteItemPromptNo"),
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = self.props.performSetFavorite,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.FavouriteItemPromptYes"),
						isDelayedInput = true,
						enableInputDelayed = true,
						delayInputSeconds = 3,
					},
					isDefaultChild = false,
				},
			},
		},
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = self.props.screenSize,
		middleContent = self.renderAlertMiddleContent,
		isMiddleContentFocusable = false,
	})
end

local function mapStateToProps(props)
	return {
		itemId = props.promptInfo.itemId,
		itemType = props.promptInfo.itemType,
		itemName = props.promptInfo.itemName,
		shouldFavorite = props.promptInfo.shouldFavorite,
		screenSize = props.screenSize,
	}
end

local function mapDispatchToProps(callback)
	return {
		performSetFavorite = function()
			return callback(PerformSetFavorite)
		end,

		signalSetFavoritePermissionDenied = function()
			return callback(SignalSetFavoritePermissionDenied)
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(SetFavoritePrompt)