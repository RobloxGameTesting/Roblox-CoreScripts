local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local Package = script.Parent.Parent
local Colors = require(Package.Colors)
local Constants = require(Package.Constants)
local SetTryingOnInfo = require(Package.Actions.SetTryingOnInfo)
local TryOnItem = require(Package.Thunks.TryOnItem)
local getSelectionImageObjectRounded = require(Package.getSelectionImageObjectRounded)

local TryOn = require(script.Parent.Common.ControllerShortcutKeycodes).TryOn

local TryOnButton = Roact.PureComponent:extend("TryOnButton")

function TryOnButton:init()
	self.selectedImage = getSelectionImageObjectRounded()

	ContextActionService:BindCoreAction(
		"TryOnGamepadShortcut",
		function(_, userInputState, _)
			if userInputState == Enum.UserInputState.End then
				self:activateButton()
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		TryOn
	)
end

function TryOnButton:activateButton()
	if not self.props.showTryOn then
		return
	end

	local assetInfo = self.props.assetInfo
	local tryOnItem = self.props.tryOnItem
	local takeOffItem = self.props.takeOffItem
	local tryingOn = self.props.tryingOnInfo.tryingOn
	local partOfBundleAndOffsale = self.props.partOfBundleAndOffsale
	local bundleId = self.props.bundleId

	local isHumanoidRigTypeR6 = assetInfo
		and self.props.localPlayerModel
		and Constants.LayeredAssetTypes[assetInfo.assetTypeId] ~= nil
		and self.props.localPlayerModel.Humanoid.RigType == Enum.HumanoidRigType.R6

	if not isHumanoidRigTypeR6 then
		if tryingOn then
			takeOffItem()
		else
			tryOnItem(true, assetInfo.assetId, assetInfo.assetTypeId, partOfBundleAndOffsale, bundleId)
		end
	end
end

function TryOnButton:willUnmount()
	ContextActionService:UnbindCoreAction("TryOnGamepadShortcut")
end

function TryOnButton:render()
	local tryingOn = self.props.tryingOnInfo.tryingOn
	local showTryOn = self.props.showTryOn
	local locale = self.props.locale
	local assetInfo = self.props.assetInfo
	local tryOnButtonRef = self.props.tryOnButtonRef
	local text = tryingOn and "InGame.InspectMenu.Action.TakeOff" or "InGame.InspectMenu.Action.TryOn"
	local isHumanoidRigTypeR6 = assetInfo
		and self.props.localPlayerModel
		and Constants.LayeredAssetTypes[assetInfo.assetTypeId] ~= nil
		and self.props.localPlayerModel.Humanoid.RigType == Enum.HumanoidRigType.R6

	return Roact.createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Size = UDim2.new(0.5, -32, 0, 44),
		Visible = showTryOn,
		LayoutOrder = 2,
		Image = "rbxasset://textures/ui/InspectMenu/Button_outline.png",
		ImageTransparency = if isHumanoidRigTypeR6 then 0.5 else 0,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(5, 5, 120, 20),
	}, {
		SelectionGainedImage = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = false,
			Image = "rbxasset://textures/ui/InspectMenu/Button_white.png",
			ImageColor3 = Colors.Pumice,
		}),
		TryOnTextKey = Roact.createElement("TextButton", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Text = RobloxTranslator:FormatByKeyForLocale(text, locale),
			Font = AppFonts.default:getDefault(),
			TextSize = 16,
			TextColor3 = Colors.White,
			TextTransparency = if isHumanoidRigTypeR6 then 0.5 else 0,
			SelectionImageObject = self.selectedImage,
			ZIndex = 2,
			[Roact.Event.SelectionGained] = function(guiObject)
				guiObject.Parent.SelectionGainedImage.Visible = true
				guiObject.TextColor3 = Colors.Carbon
			end,
			[Roact.Event.SelectionLost] = function(guiObject)
				guiObject.Parent.SelectionGainedImage.Visible = false
				guiObject.TextColor3 = Colors.White
			end,
			[Roact.Ref] = tryOnButtonRef,
			[Roact.Event.Activated] = function()
				self:activateButton()
			end,
		}),
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		locale = data.locale,
		view = data.view,
		assetInfo = data.assets[assetId],
		bundleInfo = data.bundles,
		tryingOnInfo = data.tryingOnInfo,
	}
end, function(callback)
	return {
		tryOnItem = function(p, p2, p3, p4, p5)
			callback(TryOnItem(p, p2, p3, p4, p5))
		end,
		takeOffItem = function()
			callback(SetTryingOnInfo(false, nil, nil))
		end,
	}
end)(TryOnButton)