local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local SharedFlags = require(parent.SharedFlags)
local types = require(script.types)
local createUnreadStore = require(script.createUnreadStore)

local requestBuildSuggestions = require(script.BuildSuggestions.requestBuildSuggestions)

local StudioAskUserTool = require(script.StudioAskUserTool)

local StudioProposePlanTool = require(script.StudioProposePlanTool)
local SubagentTasks = require(script.SubagentTasks)
local StudioClientLogsTool = require(script.StudioClientLogsTool)
local StudioClientDataModelTools = require(script.StudioClientDataModelTools)
local StudioManageDevProductTool = require(script.StudioManageDevProductTool)
local FFlagBuildExperienceManageGamePass = SharedFlags.FFlagBuildExperienceManageGamePass
local FFlagBuildExperienceManageSubscription = SharedFlags.FFlagBuildExperienceManageSubscription
local FFlagBuildExperienceManageMonetizationTool = SharedFlags.FFlagBuildExperienceManageMonetizationTool
local PreviewSpecs = require(script.PreviewSpecs)
local serverQueueStoreTypes = require(script.Queue.serverQueueStoreTypes)
local mockQueueServerTypes = require(script.Queue.mockQueueServerTypes)

return {
	FFlagBuildAgentAdCampaignCard = require(script.FFlagBuildAgentAdCampaignCard),
	FFlagBuildExperienceThoughtStatus = require(script.FFlagBuildExperienceThoughtStatus),
	FFlagBuildExperiencePromptQueue = require(script.FFlagBuildExperiencePromptQueue),
	FFlagBuildExperienceGameListLiveHeader = require(script.FFlagBuildExperienceGameListLiveHeader),
	FFlagBuildExperienceGameListSaveTitle = require(script.FFlagBuildExperienceGameListSaveTitle),
	getCreatorAgentChatStore = require(script.getCreatorAgentChatStore),
	getUnreadStore = require(script.getUnreadStore),
	unreadGameDots = require(script.unreadGameDots),

	setUnreadStoreReporter = function(reporter)
		require(script.unreadStoreTelemetry).setReporter(reporter)
	end,
	createUnreadStore = createUnreadStore,
	createCreatorAgentChatStore = require(script.createCreatorAgentChatStore),
	createMockStore = require(script.createMockStore),
	TurnStateReducer = require(script.turnState),
	PublishToolUtils = require(script.publishToolUtils),
	ResumeNotification = require(script.ResumeNotification),
	StudioAskUserTool = StudioAskUserTool,
	StudioProposePlanTool = StudioProposePlanTool,
	SubagentTasks = SubagentTasks,
	SubagentTaskStatus = types.SubagentTaskStatus,
	SubagentTaskCategory = types.SubagentTaskCategory,
	RequestFailureKind = types.RequestFailureKind,
	StudioClientLogsTool = StudioClientLogsTool,
	StudioClientDataModelTools = StudioClientDataModelTools,
	StudioManageDevProductTool = StudioManageDevProductTool,
	StudioManageGamePassTool =
		if FFlagBuildExperienceManageGamePass then require(script.StudioManageGamePassTool) else nil,

	StudioManageSubscriptionTool =
		if FFlagBuildExperienceManageSubscription then require(script.StudioManageSubscriptionTool) else nil,

	StudioManageMonetizationTool =
		if FFlagBuildExperienceManageMonetizationTool then require(script.StudioManageMonetizationTool) else nil,

	ClientToolItems = require(script.ClientToolItems),
	decodeAdCampaignEligibilityResult = require(script.decodeAdCampaignEligibilityResult),
	classifyAdCampaignFailure = require(script.classifyAdCampaignFailure),
	requestBuildSuggestions = requestBuildSuggestions,
	debug = require(script.debug),
	experimentOverride = require(script.experimentOverride),
	chatOpenTelemetry = require(script.chatOpenTelemetry),
	captureSendConfiguration = require(script.sendConfiguration).capture,
	PreviewSpecs = PreviewSpecs,
	ServerQueue = {
		createServerQueueStore = function(player)
			return require(script.Queue.createServerQueueStore)(player)
		end,
		createQueueTransport = function(p, p2)
			return require(script.Queue.createQueueTransport)(p, p2)
		end,

		createMockQueueServer = function(player)
			return require(script.Queue.createMockQueueServer)(player)
		end,
		serverQueueMode = require(script.Queue.serverQueueMode),

		QUEUE_CLIENT_MARKER = require(script.Acp.AcpProtocol).QueueClientMarker,
	},
	ErrorCodes = require(script.Acp.AcpProtocol).ErrorCodes,
	resolveCreatorAgentAcp = require(script.Env.resolveAcpUrl).resolveCreatorAgentAcp,
}