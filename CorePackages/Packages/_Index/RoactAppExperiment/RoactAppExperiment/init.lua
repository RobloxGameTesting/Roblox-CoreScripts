local RunService = game:GetService("RunService")
local IXPService = game:GetService("IXPService")

local Roact = require(script.Parent.Roact)
local t = require(script.Parent.t)
local Cryo = require(script.Parent.Cryo)
local Symbol = require(script.Symbol)

local ExperimentContext = require(script.ExperimentContext)
local IxpServiceProp = Symbol.named("IxpServiceProp")

local function registerUserLayers(items)
	assert(t.table(items))
	if IXPService ~= nil then
		if RunService:IsStudio() then
			IXPService:ClearUserLayers()
		end

		local list = {}
		for _, item in pairs(items) do
			table.insert(list, item)
		end

		IXPService:RegisterUserLayers(list)
	end
end

local function initializeUserLayers(p: number)
	if IXPService ~= nil then
		IXPService:InitializeUserLayers(p)
	end
end

local function clearUserLayers()
	if IXPService ~= nil then
		IXPService:ClearUserLayers()
	end
end

local function connect(key: string, key2: string, key3: string, key4: string, key5: string)
	assert(t.string(key))
	assert(t.string(key2))
	assert(t.string(key3))
	assert(t.string(key4))
	assert(t.string(key5))

	return function(list, callback, flag: boolean?)
		if flag == nil then
			flag = true
		end

		local traceback = debug.traceback()
		assert(type(list) == "table", "connect expects layerNames to be a list of layers")
		assert(type(callback) == "function", "connect expects mapLayersToProps to be a function")

		return function(p)
			if p == nil then
				local message = string.format(
					"connect returns a function that must be passed a component.\n Check the connection at:\n %s",
					traceback
				)

				error(message, 2)
			end

			local text = ("AppExperiment(%s)"):format(tostring(p))
			local extended = Roact.PureComponent:extend(text)

			function extended:init()
				self.onLoadingStatusChangeConnection = nil
				self.state = {
					layerToVariables = {},
					layerLoadingStatus = Enum.IXPLoadingStatus.None,
				}

				function self.updateStateLayerData(layerLoadingStatus)
					local ixpServiceProp = self.props[IxpServiceProp]

					if ixpServiceProp ~= nil then
						local layerToVariables = {}
						for _, item in ipairs(list) do
							layerToVariables[item] = ixpServiceProp[key3](ixpServiceProp, item)
						end

						self:setState({
							layerToVariables = layerToVariables,
							layerLoadingStatus = layerLoadingStatus,
						})
					end
				end

				function self.logAllLayersExposure(ixpLoadingStatus)
					local ixpServiceProp = self.props[IxpServiceProp]

					if ixpServiceProp ~= nil and ixpLoadingStatus == Enum.IXPLoadingStatus.Initialized and flag then
						for _, item in ipairs(list) do
							local ixpLoadingStatus2 = ixpServiceProp[key5](ixpServiceProp, item)
							if ixpLoadingStatus2 == Enum.IXPLoadingStatus.Initialized then
								ixpServiceProp[key4](ixpServiceProp, item)
							end
						end
					end
				end

				local ixpServiceProp = self.props[IxpServiceProp]

				if ixpServiceProp ~= nil then
					local result = ixpServiceProp[key2](ixpServiceProp)
					self.updateStateLayerData(result)
				end
			end

			function extended:render()
				local joined = Cryo.Dictionary.join(self.props, { [IxpServiceProp] = Cryo.None })
				local result = callback(self.state.layerToVariables, joined)
				local joined2 = Cryo.Dictionary.join(joined, result)
				return Roact.createElement(p, joined2)
			end

			function extended:didMount()
				local ixpServiceProp = self.props[IxpServiceProp]

				if ixpServiceProp ~= nil then
					self.onLoadingStatusChangeConnection = ixpServiceProp[key]:Connect(
						function(_)
							local layerLoadingStatus = ixpServiceProp[key2](ixpServiceProp)
							if self.state.layerLoadingStatus ~= layerLoadingStatus then
								self.updateStateLayerData(layerLoadingStatus, key3)
								self.logAllLayersExposure(layerLoadingStatus)
							end
						end
					)

					local layerLoadingStatus = ixpServiceProp[key2](ixpServiceProp)
					if self.state.layerLoadingStatus ~= layerLoadingStatus then
						self.updateStateLayerData(layerLoadingStatus, key3)
					end

					self.logAllLayersExposure(layerLoadingStatus)
				end
			end

			function extended:willUnmount()
				if self.onLoadingStatusChangeConnection ~= nil then
					self.onLoadingStatusChangeConnection:Disconnect()
				end
			end

			return function(p)
				return Roact.createElement(ExperimentContext.Consumer, {
					render = function(p2)
						assert(
							p[IxpServiceProp] == nil,
							"Symbol 'IxpServiceProp' should never exist in the incoming props."
						)

						local joined = Cryo.Dictionary.join(p, { [IxpServiceProp] = p2 })
						return Roact.createElement(extended, joined)
					end,
				})
			end
		end
	end
end

local connectBrowserTrackerLayer = connect(
	"OnBrowserTrackerLayerLoadingStatusChanged",
	"GetBrowserTrackerLayerLoadingStatus",
	"GetBrowserTrackerLayerVariables",
	"LogBrowserTrackerLayerExposure",
	"GetBrowserTrackerStatusForLayer"
)

local connectUserLayer = connect(
	"OnUserLayerLoadingStatusChanged",
	"GetUserLayerLoadingStatus",
	"GetUserLayerVariables",
	"LogUserLayerExposure",
	"GetUserStatusForLayer"
)

return {
	Provider = ExperimentContext.Provider,
	Consumer = ExperimentContext.Consumer,
	Context = ExperimentContext,
	registerUserLayers = registerUserLayers,
	initializeUserLayers = initializeUserLayers,
	clearUserLayers = clearUserLayers,
	useBrowserTrackerExperiment = require(script.useBrowserTrackerExperiment),
	useUserExperiment = require(script.useUserExperiment),
	useIXPService = require(script.useIXPService),

	connectBrowserTrackerLayer = connectBrowserTrackerLayer,
	connectUserLayer = connectUserLayer,
	MockIXPService = require(script.MockIXPService),
}