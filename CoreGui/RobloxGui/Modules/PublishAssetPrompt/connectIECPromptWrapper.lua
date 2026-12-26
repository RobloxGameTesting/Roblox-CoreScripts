local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Cryo = require(CorePackages.Packages.Cryo)
local Signals = require(CorePackages.Packages.Signals)
local useSignalState = require(CorePackages.Packages.SignalsReact).useSignalState

local parent = script.Parent
local GetIECPublishPromptStore = require(parent.Stores.GetIECPublishPromptStore)

local createIECPublishPromptStore = require(parent.Stores.GetIECPublishPromptStore.createIECPublishPromptStore)

local function IECPromptWrapper(props)
	local signalState = useSignalState(props.getMappedProps)
	return React.createElement(props.component, Cryo.Dictionary.union(props.componentProps, signalState))
end

local function renderConnection(props)
	return React.createElement(IECPromptWrapper, {
		component = props.component,
		getMappedProps = props.getMappedProps,
		componentProps = props.props,
	})
end

local function connectIECPromptWrapper(callback)
	return function(component)
		local extended = React.PureComponent:extend("IECPromptWrapper(" .. tostring(component) .. ")")
		extended.component = component
		extended.render = renderConnection
		extended.getMappedProps = Signals.createComputed(function(p)
			local iecPublishPromptStore = GetIECPublishPromptStore(false)
			return callback(iecPublishPromptStore, p)
		end, Cryo.Dictionary.equals)

		return extended
	end
end

return connectIECPromptWrapper