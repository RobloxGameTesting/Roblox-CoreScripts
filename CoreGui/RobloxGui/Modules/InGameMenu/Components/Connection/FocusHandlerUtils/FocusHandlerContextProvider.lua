local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local FocusHandlerContext = require(script.Parent.FocusHandlerContext)

local FocusHandlerContextProvider = Roact.PureComponent:extend("FocusHandlerContextProvider")

function FocusHandlerContextProvider:init()
	self.state = {
		candidateHandlerId = nil,
		currentHandlerId = nil,
	}
	self.previousSelections = {}
end

function FocusHandlerContextProvider:requestFocusForHandlerId(currentHandlerId)
	self:setState(function(p)
		if p.currentHandlerId == nil then
			return { currentHandlerId = currentHandlerId }
		end
		if currentHandlerId ~= p.currentHandlerId then
			return { candidateHandlerId = currentHandlerId }
		end
		return nil
	end)
end

function FocusHandlerContextProvider:blurCurrentFocusHandler(currentHandlerId, flag)
	self:setState(function(p)
		if p.currentHandlerId == currentHandlerId then
			local selectedCoreObject
			if not flag then
				selectedCoreObject = GuiService.SelectedCoreObject
			end

			self.previousSelections[currentHandlerId] = selectedCoreObject

			if p.candidateHandlerId ~= nil then
				return {
					currentHandlerId = p.candidateHandlerId,
					candidateHandlerId = Roact.None,
				}
			end
			return { currentHandlerId = Roact.None }
		end

		return nil
	end)
end

function FocusHandlerContextProvider:forgetLastSelectionForHandlerId(key)
	self.previousSelections[key] = nil
end

function FocusHandlerContextProvider:render()
	return Roact.createElement(FocusHandlerContext.Provider, {
		value = {
			currentHandlerId = self.state.currentHandlerId,
			candidateHandlerId = self.state.candidateHandlerId,
			previousSelections = self.previousSelections,
			requestFocusForHandlerId = function(currentHandlerId)
				self:requestFocusForHandlerId(currentHandlerId)
			end,
			forgetLastSelectionForHandlerId = function(p)
				self:forgetLastSelectionForHandlerId(p)
			end,
			blurCurrentFocusHandler = function(currentHandlerId, p)
				self:blurCurrentFocusHandler(currentHandlerId, p)
			end,
		},
	}, self.props[Roact.Children])
end

return FocusHandlerContextProvider