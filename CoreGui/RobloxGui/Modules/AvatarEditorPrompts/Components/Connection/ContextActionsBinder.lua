local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local CloseOpenPrompt = require(parent3.Thunks.CloseOpenPrompt)

local ContextActionsBinder = Roact.PureComponent:extend("ContextActionsBinder")

ContextActionsBinder.validateProps = t.strictInterface({
	promptOpen = t.boolean,

	closeOpenPrompt = t.callback,
})

function ContextActionsBinder:init()
	self.actionsBound = false
end

function ContextActionsBinder:bindActions()
	if self.actionsBound then
		return
	end

	self.actionsBound = true

	ContextActionService:BindCoreAction(
		"CloseAvatarEditorPrompt",
		function(_, userInputState, _)
			if GuiService.MenuIsOpen then
				return Enum.ContextActionResult.Pass
			end

			if userInputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			self.props.closeOpenPrompt()
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.KeyCode.Escape
	)
end

function ContextActionsBinder:unbindActions()
	if not self.actionsBound then
		return
	end

	self.actionsBound = false

	ContextActionService:UnbindCoreAction("CloseAvatarEditorPrompt")
end

function ContextActionsBinder:didMount()
	if self.props.promptOpen then
		self:bindActions()
	end
end

function ContextActionsBinder:render()
	return nil
end

function ContextActionsBinder:didUpdate(p, _)
	if self.props.promptOpen ~= p.promptOpen then
		if self.props.promptOpen then
			self:bindActions()
		else
			self:unbindActions()
		end
	end
end

function ContextActionsBinder:willUnmount()
	if self.actionsBound then
		self:unbindActions()
	end
end

local function mapStateToProps(props)
	return {
		promptOpen = props.promptInfo.promptType ~= nil,
	}
end

local function mapDispatchToProps(callback)
	return {
		closeOpenPrompt = function()
			return callback(CloseOpenPrompt)
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(ContextActionsBinder)