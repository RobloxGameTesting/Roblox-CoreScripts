local CorePackages = game:GetService("CorePackages")
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local t = InGameMenuDependencies.t
local Roact = InGameMenuDependencies.Roact
local Cryo = InGameMenuDependencies.Cryo

local GetFFlagIGMGamepadSelectionHistory = require(script.Parent.Parent.Parent.Flags.GetFFlagIGMGamepadSelectionHistory)
local FocusHandlerContext = require(script.Parent.FocusHandlerUtils.FocusHandlerContext)

local id = 1

local FocusHandler = Roact.PureComponent:extend("FocusHandler")

FocusHandler.validateProps = t.strictInterface({
	isFocused = t.boolean,

	didFocus = t.optional(t.callback),

	didBlur = t.optional(t.callback),

	shouldForgetPreviousSelection = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.boolean) or nil,

	currentHandlerId = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.number) or nil,
	candidateHandlerId = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.number) or nil,
	previousSelections = GetFFlagIGMGamepadSelectionHistory() and t.table or nil,
	requestFocusForHandlerId = GetFFlagIGMGamepadSelectionHistory() and t.callback or nil,
	forgetLastSelectionForHandlerId = GetFFlagIGMGamepadSelectionHistory() and t.callback or nil,
	blurCurrentFocusHandler = GetFFlagIGMGamepadSelectionHistory() and t.callback or nil,

	[Roact.Children] = t.optional(t.table),
})

if GetFFlagIGMGamepadSelectionHistory() then
	function FocusHandler:init()
		self.id = id
		id += 1
	end
end

function FocusHandler:render()
	return Roact.createFragment(self.props[Roact.Children])
end

if GetFFlagIGMGamepadSelectionHistory() then
	function FocusHandler:didMount()
		if self.props.isFocused then
			self.props.requestFocusForHandlerId(self.id)
		end
	end
else
	function FocusHandler:didMount()
		if self.props.isFocused then
			self.props.didFocus()
		end
	end
end

if GetFFlagIGMGamepadSelectionHistory() then
	function FocusHandler:didUpdate(data)
		local v = self.props.shouldForgetPreviousSelection and not data.shouldForgetPreviousSelection

		local previousSelection = self.props.previousSelections[self.id]
		if v or previousSelection ~= nil and not previousSelection:IsDescendantOf(game) then
			self.props.forgetLastSelectionForHandlerId(self.id)

			previousSelection = nil
		end

		local hasCandidateHandlerId = self.props.candidateHandlerId ~= self.id and self.props.candidateHandlerId ~= nil
		local hasCandidateHandlerId2 = data.candidateHandlerId ~= self.id and data.candidateHandlerId ~= nil
		local flag = self.props.currentHandlerId == self.id and data.currentHandlerId ~= self.id
		local flag2 = self.props.currentHandlerId == nil
			and data.currentHandlerId ~= nil
			and data.currentHandlerId ~= self.id

		local isFocused = flag2 and not hasCandidateHandlerId and self.props.isFocused
		local propsIsFocused = not data.isFocused and self.props.isFocused

		local v2 = data.isFocused and not self.props.isFocused or hasCandidateHandlerId and not hasCandidateHandlerId2
		local flag3 = data.currentHandlerId == self.id and self.props.currentHandlerId ~= self.id

		if propsIsFocused or isFocused then
			self.props.requestFocusForHandlerId(self.id)
		elseif flag and self.props.didFocus then
			self.props.didFocus(previousSelection)
		end

		if v2 and self.props.currentHandlerId == self.id then
			self.props.blurCurrentFocusHandler(self.id, self.props.shouldForgetPreviousSelection)
		end

		if flag3 and self.props.didBlur then
			self.props.didBlur()
		end
	end
else
	function FocusHandler:didUpdate(p)
		if self.props.isFocused and not p.isFocused and self.props.didFocus then
			self.props.didFocus()
		elseif not self.props.isFocused and p.isFocused and self.props.didBlur then
			self.props.didBlur()
		end
	end
end

if GetFFlagIGMGamepadSelectionHistory() then
	function FocusHandler:willUnmount()
		if self.props.isFocused then
			self.props.blurCurrentFocusHandler(self.id, true)
			if self.props.didBlur then
				self.props.didBlur()
			end
		else
			self.props.forgetLastSelectionForHandlerId(self.id)
		end
	end
else
	function FocusHandler:willUnmount()
		if self.props.isFocused and self.props.didBlur then
			self.props.didBlur()
		end
	end
end

if GetFFlagIGMGamepadSelectionHistory() then
	local function FocusHandlerWithContext(p)
		return Roact.createElement(FocusHandlerContext.Consumer, {
			render = function(props)
				return Roact.createElement(
					FocusHandler,
					Cryo.Dictionary.join(p, {
						currentHandlerId = props.currentHandlerId,
						previousSelections = props.previousSelections,
						requestFocusForHandlerId = props.requestFocusForHandlerId,
						forgetLastSelectionForHandlerId = props.forgetLastSelectionForHandlerId,
						blurCurrentFocusHandler = props.blurCurrentFocusHandler,
						candidateHandlerId = props.candidateHandlerId,
					})
				)
			end,
		})
	end
	return FocusHandlerWithContext
end
return FocusHandler