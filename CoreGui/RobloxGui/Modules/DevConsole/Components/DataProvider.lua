local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Components
local Constants = require(script.Parent.Parent.Constants)
local LogData = require(Components.Log.LogData)
local ClientMemoryData = require(Components.Memory.ClientMemoryData)
local ServerMemoryData = require(Components.Memory.ServerMemoryData)
local NetworkData = require(Components.Network.NetworkData)
local ServerScriptsData = require(Components.Scripts.ServerScriptsData)
local DataStoresData = require(Components.DataStores.DataStoresData)
local ServerStatsData = require(Components.ServerStats.ServerStatsData)
local ActionBindingsData = require(Components.ActionBindings.ActionBindingsData)
local ServerJobsData = require(Components.ServerJobs.ServerJobsData)
local DebugVisualizationsData = require(Components.DebugVisualizations.DebugVisualizationsData)
local LuauHeapData = require(Components.LuauHeap.LuauHeapData)
local VoiceChatData = require(Components.VoiceChat.VoiceChatData)
local VoiceDebugData = require(Components.VoiceDebug.VoiceDebugData)
local GetFFlagVoiceDebugConsoleV2 = require(Components.VoiceDebug.GetFFlagVoiceDebugConsoleV2)
local DataContext = require(Components.DataContext)

local DataProvider = Roact.Component:extend("DataProvider")

local engineFeature = game:GetEngineFeature(Constants.EngineFeature.VoiceChatDevConsoleTab)
local defineFastFlag = game:DefineFastFlag("DevConsoleStartDataOnMount", false)

function DataProvider:init()
	self:setState({
		DevConsoleData = {
			ClientLogData = LogData.new(true),
			ServerLogData = LogData.new(false),
			ClientMemoryData = ClientMemoryData.new(),
			ServerMemoryData = ServerMemoryData.new(),
			ClientNetworkData = NetworkData.new(true),
			ServerNetworkData = NetworkData.new(false),
			ServerScriptsData = ServerScriptsData.new(),
			DataStoresData = DataStoresData.new(),
			ServerStatsData = ServerStatsData.new(),
			ActionBindingsData = ActionBindingsData.new(),
			ServerJobsData = ServerJobsData.new(),
			DebugVisualizationsData = DebugVisualizationsData.new(),
			LuauHeapData = LuauHeapData.new(),
			VoiceChatData = if engineFeature and not GetFFlagVoiceDebugConsoleV2() then VoiceChatData.new() else nil,

			VoiceDebugData = if GetFFlagVoiceDebugConsoleV2() then VoiceDebugData.new() else nil,
		},
	})
end

function DataProvider:didMount()
	self.state.DevConsoleData.ClientLogData:start()
	self.state.DevConsoleData.ClientMemoryData:start()

	if GetFFlagVoiceDebugConsoleV2() then
		self.state.DevConsoleData.VoiceDebugData:start()
		if not self.props.isVisible then
			self.state.DevConsoleData.VoiceDebugData:pausePartyPoll()
		end
	elseif engineFeature then
		self.state.DevConsoleData.VoiceChatData:start()
	end

	if defineFastFlag and self.props.isDeveloperView then
		for _, devConsoleData in pairs(self.state.DevConsoleData) do
			if not devConsoleData:isRunning() then
				devConsoleData:start()
			end
		end
	end
end

function DataProvider:didUpdate(p)
	if GetFFlagVoiceDebugConsoleV2() and self.props.isVisible ~= p.isVisible then
		local voiceDebugData = self.state.DevConsoleData.VoiceDebugData
		if self.props.isVisible then
			voiceDebugData:resumePartyPoll()
		else
			voiceDebugData:pausePartyPoll()
		end
	end
end

function DataProvider:willUnmount()
	if GetFFlagVoiceDebugConsoleV2() then
		self.state.DevConsoleData.VoiceDebugData:stop()
	end
end

function DataProvider:willUpdate(p, _)
	if p.isDeveloperView and not self.props.isDeveloperView then
		for _, devConsoleData in pairs(self.state.DevConsoleData) do
			if not devConsoleData:isRunning() then
				devConsoleData:start()
			end
		end
	end
end

function DataProvider:render()
	return Roact.createElement(
		DataContext.Provider,
		{ value = self.state.DevConsoleData },
		Roact.oneChild(self.props[Roact.Children])
	)
end

local function mapStateToProps(props, _)
	return {
		isDeveloperView = props.MainView.isDeveloperView,
		isVisible = not props.DisplayOptions or props.DisplayOptions.isVisible,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, nil)(DataProvider)