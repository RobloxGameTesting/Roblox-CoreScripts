local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)

local ButtonType = UIBlox.App.Button.Enum.ButtonType

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local PromptWithTextField = require(parent.Prompts.PromptWithTextField)

local SignalCreateOutfitPermissionDenied = require(parent2.Thunks.SignalCreateOutfitPermissionDenied)
local PerformCreateOutfit = require(parent2.Thunks.PerformCreateOutfit)

local EnterOutfitNamePrompt = Roact.PureComponent:extend("EnterOutfitNamePrompt")

EnterOutfitNamePrompt.validateProps = t.strictInterface({
	screenSize = t.Vector2,

	signalCreateOutfitPermissionDenied = t.callback,
	performCreateOutfit = t.callback,
})

function EnterOutfitNamePrompt:init()
	self:setState({
		outfitName = "",
		alertPosition = UDim2.fromScale(0.5, 0.5),
	})

	self.textBoxRef = Roact.createRef()

	function self.confirmCreateOutfit()
		self.props.performCreateOutfit(self.state.outfitName)
	end

	function self.textUpdated(outfitName)
		self:setState({ outfitName = outfitName })
	end
end

function EnterOutfitNamePrompt:render()
	return Roact.createElement(PromptWithTextField, {
		fieldText = self.state.outfitName,
		onFieldTextUpdated = self.textUpdated,

		title = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.EnterOutfitNamePromptTitle"),
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = self.props.signalCreateOutfitPermissionDenied,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.EnterOutfitNamePromptNo"),
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						isDisabled = self.state.outfitName == "",
						onActivated = self.confirmCreateOutfit,
						text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.EnterOutfitNamePromptYes"),
					},
					isDefaultChild = false,
				},
			},
		},
	})
end

local function mapStateToProps(props)
	return { screenSize = props.screenSize }
end

local function mapDispatchToProps(callback)
	return {
		signalCreateOutfitPermissionDenied = function()
			return callback(SignalCreateOutfitPermissionDenied)
		end,

		performCreateOutfit = function(outfitName)
			return callback(PerformCreateOutfit(outfitName))
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(EnterOutfitNamePrompt)