local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local DevConsole = script.Parent.DevConsole
local Constants = require(DevConsole.Constants)

local Components = DevConsole.Components
local DevConsoleWindow = require(Components.DevConsoleWindow)
local DataProvider = require(Components.DataProvider)
local MainViewLog = require(Components.Log.MainViewLog)
local MainViewMemory = require(Components.Memory.MainViewMemory)
local MainViewNetwork = require(Components.Network.MainViewNetwork)
local MainViewScripts = require(Components.Scripts.MainViewScripts)
local MainViewDataStores = require(Components.DataStores.MainViewDataStores)
local MainViewServerStats = require(Components.ServerStats.MainViewServerStats)
local MainViewActionBindings = require(Components.ActionBindings.MainViewActionBindings)
local MainViewServerJobs = require(Components.ServerJobs.MainViewServerJobs)
local MainViewMicroProfiler = require(Components.MicroProfiler.MainViewMicroProfiler)
local MainViewScriptProfiler = require(Components.ScriptProfiler.MainViewScriptProfiler)
local MainViewDebugVisualizations = require(Components.DebugVisualizations.MainViewDebugVisualizations)
local MainViewLuauHeap = require(Components.LuauHeap.MainViewLuauHeap)
local MainViewVoiceChat = require(Components.VoiceChat.MainViewVoiceChat)
local MainViewVoiceDebug = require(Components.VoiceDebug.MainViewVoiceDebug)
local GetFFlagVoiceDebugConsoleV2 = require(Components.VoiceDebug.GetFFlagVoiceDebugConsoleV2)
local IsVoiceDebugTabEngineVersionSupported = require(Components.VoiceDebug.IsVoiceDebugTabEngineVersionSupported)
local GetFFlagDevConsoleVoiceDebugPlayerVisible = require(Components.GetFFlagDevConsoleVoiceDebugPlayerVisible)
local VoiceDebugRoleTab = require(Components.VoiceDebug.VoiceDebugRoleTab)
local VoiceDebugRoleConstants = require(Components.VoiceDebug.VoiceDebugRoleConstants)
local MainViewRequestOrchestrator = require(Components.RequestOrchestrator.MainViewRequestOrchestrator)

local RCCProfilerDataCompleteListener = require(Components.MicroProfiler.RCCProfilerDataCompleteListener)
local getClientReplicator = require(DevConsole.Util.getClientReplicator)

local MainView = require(DevConsole.Reducers.MainView)
local DevConsoleReducer = require(DevConsole.Reducers.DevConsoleReducer)

local Actions = DevConsole.Actions
local SetDevConsoleVisibility = require(Actions.SetDevConsoleVisibility)
local SetTabList = require(Actions.SetTabList)

local MiddleWare = DevConsole.MiddleWare
local DevConsoleAnalytics = require(MiddleWare.DevConsoleAnalytics)

local PlayerPermissionsModule = require(CoreGui.RobloxGui.Modules.PlayerPermissionsModule)

local scriptProfiler = game:GetEngineFeature("ScriptProfiler")

local isEnabled = game:DefineFastFlag("DevConsoleRequestOrchestratorTab2", false)
local defineFastFlag = game:DefineFastFlag("DevConsoleAdminSeesDevTabs", false)

local inputDebugDevConsole = game:GetEngineFeature("InputDebugDevConsole")
local v = if inputDebugDevConsole then 1 else 0
local MainViewInputDebug = if inputDebugDevConsole then require(Components.InputDebug.MainViewInputDebug) else nil

local default = require(CoreGui.RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local lastVoiceChatAvailable = false

local state = {
	Log = {
		tab = MainViewLog,
		layoutOrder = 1,
		hasClientServer = true,
	},
	Memory = {
		tab = MainViewMemory,
		layoutOrder = 2,
		hasClientServer = true,
	},
	Network = {
		tab = MainViewNetwork,
		layoutOrder = 3,
		hasClientServer = true,
	},
	Scripts = {
		tab = MainViewScripts,
		layoutOrder = 4,
	},
	DataStores = {
		tab = MainViewDataStores,
		layoutOrder = 5,
	},
	ServerStats = {
		tab = MainViewServerStats,
		layoutOrder = 6,
	},
	ActionBindings = {
		tab = MainViewActionBindings,
		layoutOrder = 7,
	},
	ServerJobs = {
		tab = MainViewServerJobs,
		layoutOrder = 8,
	},
	MicroProfiler = {
		tab = MainViewMicroProfiler,
		layoutOrder = 9,
	},
	DebugVisualizations = {
		tab = MainViewDebugVisualizations,
		layoutOrder = 10,
	},
	ScriptProfiler = if scriptProfiler
		then {
			tab = MainViewScriptProfiler,
			layoutOrder = 11,
		}
		else nil,

	LuauHeap = {
		tab = MainViewLuauHeap,
		layoutOrder = 12,
	},
	["Input Debug"] = if inputDebugDevConsole
		then {
			tab = MainViewInputDebug,
			layoutOrder = 13,
		}
		else nil,
}

local v2 = {
	Log = {
		tab = MainViewLog,
		layoutOrder = 1,
	},
	Memory = {
		tab = MainViewMemory,
		layoutOrder = 2,
	},
	ScriptProfiler = if scriptProfiler
		then {
			tab = MainViewScriptProfiler,
			layoutOrder = 3,
		}
		else nil,

	LuauHeap = {
		tab = MainViewLuauHeap,
		layoutOrder = 4,
	},

	VoiceChat = if not GetFFlagVoiceDebugConsoleV2() and game:GetEngineFeature(Constants.EngineFeature.VoiceChatDevConsoleTab) and default and default:canUseService()
		then {
			tab = MainViewVoiceChat,
			layoutOrder = 5,
		}
		else nil,
}

local tabList = {
	Log = {
		tab = MainViewLog,
		layoutOrder = 1,
	},
	Memory = {
		tab = MainViewMemory,
		layoutOrder = 2,
	},
}

local v3 = {
	VoiceChat = {
		tab = MainViewVoiceChat,
		layoutOrder = v + 13,
		isEnabled = function()
			return not GetFFlagVoiceDebugConsoleV2()
				and game:GetEngineFeature(Constants.EngineFeature.VoiceChatDevConsoleTab)
				and default ~= nil
				and default:canUseService()
		end,
	},

	VoiceDebug = {
		tab = MainViewVoiceDebug,
		layoutOrder = v + 14,
		playerVisibleLayoutOrder = v + 13,
		isEnabled = function()
			return lastVoiceChatAvailable
		end,
	},
	RequestOrchestrator = {
		tab = MainViewRequestOrchestrator,
		layoutOrder = 100,
		isEnabled = function()
			return isEnabled
		end,
	},
}

local Klass = {}
Klass.__index = Klass

local formFactors = {
	[Enum.Platform.Windows] = Constants.FormFactor.Large,
	[Enum.Platform.OSX] = Constants.FormFactor.Large,
	[Enum.Platform.IOS] = Constants.FormFactor.Small,
	[Enum.Platform.Android] = Constants.FormFactor.Small,
	[Enum.Platform.XBoxOne] = Constants.FormFactor.Console,
	[Enum.Platform.PS4] = Constants.FormFactor.Console,
	[Enum.Platform.PS3] = Constants.FormFactor.Console,
	[Enum.Platform.XBox360] = Constants.FormFactor.Console,
	[Enum.Platform.WiiU] = Constants.FormFactor.Console,
	[Enum.Platform.NX] = Constants.FormFactor.Console,
	[Enum.Platform.Ouya] = Constants.FormFactor.Console,
	[Enum.Platform.AndroidTV] = Constants.FormFactor.Console,
	[Enum.Platform.Chromecast] = Constants.FormFactor.Console,
	[Enum.Platform.Linux] = Constants.FormFactor.Large,
	[Enum.Platform.SteamOS] = Constants.FormFactor.Console,
	[Enum.Platform.WebOS] = Constants.FormFactor.Large,
	[Enum.Platform.DOS] = Constants.FormFactor.Large,
	[Enum.Platform.BeOS] = Constants.FormFactor.Large,
	[Enum.Platform.UWP] = Constants.FormFactor.Large,
	[Enum.Platform.None] = Constants.FormFactor.Large,
}

local function isAdminAsync() -- 2 equivalent calls inferred from this helper
	return PlayerPermissionsModule.IsPlayerAdminAsync(Players.LocalPlayer)
end

local function getAdminTabList()
	local clone = table.clone(state)

	for k, v in pairs(v3) do
		if v.isEnabled == nil or v.isEnabled() then
			if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
				clone[k] = {
					tab = v.tab,
					layoutOrder = v.playerVisibleLayoutOrder or v.layoutOrder,
				}
			else
				clone[k] = {
					tab = v.tab,
					layoutOrder = v.layoutOrder,
				}
			end
		end
	end

	return clone
end

function Klass.new()
	local self = {}
	setmetatable(self, Klass)

	self.init = false

	self.isDeveloperTabListActive = false
	self.isEmployee = false

	self.waitForStart = true
	self.waitForStartBindable = Instance.new("BindableEvent")
	coroutine.wrap(function()
		self:SetupDevConsole()
	end)()

	return self
end

function Klass:SetupDevConsole()
	local platform = UserInputService:GetPlatform()
	local formFactor = formFactors[platform]

	local v = {
		MainView = MainView(nil, SetTabList(tabList, "Log")),
	}

	local list = { DevConsoleAnalytics }
	self.store = Rodux.Store.new(DevConsoleReducer, v, list)

	local isVisible = self.store:getState().DisplayOptions.isVisible

	self.root = Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
		DataProvider = Roact.createElement(
			DataProvider,
			{ isDeveloperView = false },
			{
				App = Roact.createElement(
					"ScreenGui",
					{ OnTopOfCoreBlur = true, DisplayOrder = 10 },
					{
						DevConsoleWindow = Roact.createElement(DevConsoleWindow, {
							formFactor = formFactor,
							isDeveloperView = false,
							isVisible = isVisible,
							isMinimized = false,
							position = Constants.MainWindowInit.Position,
							size = Constants.MainWindowInit.Size,
							tabList = tabList,
							onCloseCallback = function(serverStatsConnection)
								self:SetServerStatsConnection(serverStatsConnection)
							end,
						}),

						RCCProfilerDataCompleteListener = Roact.createElement(RCCProfilerDataCompleteListener),
					}
				),
			}
		),
	})

	self.waitForStart = false
	self.waitForStartBindable:Fire()
end

local klass = Klass.new()

function Klass:refreshTabList()
	if self.isEmployee then
		self.store:dispatch(SetTabList(getAdminTabList(), "Log", true))
	elseif self.isDeveloperTabListActive then
		if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
			self.store:dispatch(SetTabList(table.clone(state), "Log", true))
		else
			self.store:dispatch(SetTabList(state, "Log", true))
		end
	end
end

function Klass:refreshVoiceDevConsoleAvailability()
	if not GetFFlagVoiceDebugConsoleV2() then
		return
	end

	if not default then
		return
	end

	if not IsVoiceDebugTabEngineVersionSupported.get() then
		return
	end

	local function apply()
		local voiceChatAvailable = default:VoiceChatAvailable()
		if voiceChatAvailable == lastVoiceChatAvailable then
			return
		end
		lastVoiceChatAvailable = voiceChatAvailable

		if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
			if lastVoiceChatAvailable then
				state.VoiceDebug = {
					tab = VoiceDebugRoleTab.Creator,
					layoutOrder = VoiceDebugRoleConstants.CREATOR_TAB_LAYOUT_ORDER + v,
				}
			else
				state.VoiceDebug = nil
			end
		end

		self:refreshTabList()
		if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
			self:refreshPlayerVoiceDebugTab()
		end
	end

	default:asyncInit():andThen(apply):catch(apply)
end

function Klass:refreshPlayerVoiceDebugTab()
	if not GetFFlagDevConsoleVoiceDebugPlayerVisible() then
		return
	end

	local v = GetFFlagVoiceDebugConsoleV2() and default and lastVoiceChatAvailable

	tabList.VoiceDebug = nil
	if v then
		if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
			tabList.VoiceDebug = {
				tab = VoiceDebugRoleTab.Player,
				layoutOrder = VoiceDebugRoleConstants.PLAYER_TAB_LAYOUT_ORDER,
			}
		else
			tabList.VoiceDebug = {
				tab = MainViewVoiceDebug,
				layoutOrder = 3,
			}
		end
	end

	if not self.isEmployee and not self.isDeveloperTabListActive and not self.isLegacyAdmin then
		if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
			self.store:dispatch(SetTabList(table.clone(tabList), "Log", false))
		else
			self.store:dispatch(SetTabList(tabList, "Log", false))
		end
	end
end

function Klass:Start()
	if not self.init then
		if self.waitForStart then
			self.waitForStartBindable.Event:Wait()
		end
		self.init = true
		self.element = Roact.mount(self.root, CoreGui, "DevConsoleMaster")
		local clientReplicator = getClientReplicator()

		task.spawn(function()
			if defineFastFlag then
				if isAdminAsync() then -- inferred equivalent call
					self.isEmployee = true
					self:refreshTabList()
				end
			elseif isAdminAsync() and not self.isDeveloperTabListActive then -- inferred equivalent call
				if GetFFlagDevConsoleVoiceDebugPlayerVisible() then
					self.isLegacyAdmin = true
				end
				self.store:dispatch(SetTabList(v2, "Log", false))
			end
		end)

		task.spawn(function()
			self:refreshVoiceDevConsoleAvailability()
		end)

		if clientReplicator then
			self._statsConnector = clientReplicator.StatsReceived:connect(function(_)
				if not self._statsConnector then
					return
				end
				self._statsConnector:Disconnect()
				self._statsConnector = nil

				self.isDeveloperTabListActive = true

				if defineFastFlag then
					self:refreshTabList()
				else
					self.store:dispatch(SetTabList(state, "Log", true))
				end
			end)

			self:SetServerStatsConnection(true)
		end
	end
end

function Klass:ToggleVisibility()
	if not self.init then
		if GetFFlagVoiceDebugConsoleV2() then
			self:Start()
		else
			klass:Start()
		end
	end

	self:SetVisibility(not self.store:getState().DisplayOptions.isVisible)
end

function Klass:GetVisibility()
	if not self.init then
		return false
	end

	local state = self.store:getState()
	if state and state.DisplayOptions then
		return state.DisplayOptions.isVisible and not state.DisplayOptions.isMinimized
	end

	return false
end

function Klass:SetServerStatsConnection(serverStatsConnection)
	local clientReplicator = getClientReplicator()
	if clientReplicator then
		clientReplicator:RequestServerStats(serverStatsConnection)
	end
end

function Klass:SetVisibility(serverStatsConnection)
	if type(serverStatsConnection) == "boolean" then
		if not self.init and serverStatsConnection then
			if GetFFlagVoiceDebugConsoleV2() then
				self:Start()
			else
				klass:Start()
			end
		elseif GetFFlagVoiceDebugConsoleV2() and serverStatsConnection then
			self:refreshVoiceDevConsoleAvailability()
		end

		self:SetServerStatsConnection(serverStatsConnection)

		self.store:dispatch(SetDevConsoleVisibility(serverStatsConnection))
	end
end

StarterGui:RegisterGetCore("DevConsoleVisible", function()
	return klass:GetVisibility()
end)

StarterGui:RegisterSetCore("DevConsoleVisible", function(visibility)
	if type(visibility) ~= "boolean" then
		error("DevConsoleVisible must be given a boolean value.")
	end

	klass:SetVisibility(visibility)
end)

if GetFFlagVoiceDebugConsoleV2() then
	klass.Klass = Klass
end

return klass