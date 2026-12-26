local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local LoadableImage = UIBlox.App.Loading.LoadableImage

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local SignalDeleteOutfitPermissionDenied = require(parent2.Thunks.SignalDeleteOutfitPermissionDenied)
local PerformDeleteOutfit = require(parent2.Thunks.PerformDeleteOutfit)

local AvatarEditorPromptsPolicy = require(parent2.AvatarEditorPromptsPolicy)

local DeleteOutfitPrompt = Roact.PureComponent:extend("DeleteOutfitPrompt")

DeleteOutfitPrompt.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	outfitId = t.integer,
	outfitName = t.string,

	performDeleteOutfit = t.callback,
	signalDeleteOutfitPermissionDenied = t.callback,

	showCustomOutfitNames = t.boolean,
})

function DeleteOutfitPrompt:init()
	function self.renderAlertMiddleContent()
		local image = "rbxthumb://type=Outfit&id=" .. self.props.outfitId .. "&w=150&h=150"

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
end

function DeleteOutfitPrompt:render()
	local bodyText
	if self.props.showCustomOutfitNames then
		bodyText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.DeleteOutfitPromptText", {
			RBX_NAME = self.props.outfitName,
		})
	else
		bodyText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.DeleteOutfitPromptTextNoName")
	end

	return Roact.createElement(InteractiveAlert, {
		title = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.DeleteOutfitPromptTitle"),
		bodyText = bodyText,
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = self.props.signalDeleteOutfitPermissionDenied,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.DeleteOutfitPromptNo"),
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = self.props.performDeleteOutfit,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.DeleteOutfitPromptYes"),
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
		screenSize = props.screenSize,
		outfitId = props.promptInfo.outfitId,
		outfitName = props.promptInfo.outfitName,
	}
end

local function mapDispatchToProps(callback)
	return {
		signalDeleteOutfitPermissionDenied = function()
			return callback(SignalDeleteOutfitPermissionDenied)
		end,

		performDeleteOutfit = function()
			return callback(PerformDeleteOutfit)
		end,
	}
end

DeleteOutfitPrompt = RoactRodux.connect(mapStateToProps, mapDispatchToProps)(DeleteOutfitPrompt)

DeleteOutfitPrompt = AvatarEditorPromptsPolicy.connect(function(p, _)
	return { showCustomOutfitNames = p.getCustomOutfitNames() }
end)(DeleteOutfitPrompt)

return DeleteOutfitPrompt