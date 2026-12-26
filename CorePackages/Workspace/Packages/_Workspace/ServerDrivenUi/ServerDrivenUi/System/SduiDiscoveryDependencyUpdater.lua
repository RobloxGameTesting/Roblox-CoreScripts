local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiInstrumentation = SduiCoreSystem.SduiInstrumentation
local getSduiServiceDependenciesStore = SduiCoreSystem.getSduiServiceDependenciesStore
local getSduiTokensStore = SduiCoreSystem.getSduiTokensStore
local getSduiPolicyStore = SduiCoreSystem.getSduiPolicyStore

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local useSduiDependencies = require(ServerDrivenUi.System.useSduiDependencies)
local useSduiSocialData = require(ServerDrivenUi.DataStore.useSduiSocialData)
local SduiInGameFriendsData = require(ServerDrivenUi.DataStore.SduiInGameFriendsData)

local function SduiDiscoveryDependencyUpdater()
	local sduiInstrumentation = React.useMemo(function()
		return SduiInstrumentation.new()
	end, {})

	local dependencies = useSduiDependencies(sduiInstrumentation)

	React.useEffect(function()
		getSduiServiceDependenciesStore().setDependencies(dependencies)
	end, { dependencies })

	local tokens = useTokens()
	React.useEffect(function()
		getSduiTokensStore().setTokens(tokens)
	end, { tokens })
	local appPolicy = useAppPolicy(function(p)
		return p
	end)
	React.useEffect(function()
		getSduiPolicyStore().setAppPolicy(appPolicy)
	end, { appPolicy })

	local sduiSocialData = useSduiSocialData()
	React.useEffect(function()
		SduiInGameFriendsData.setInGameFriendsByGameSignal(sduiSocialData.getInGameFriendsByGame)
	end, { sduiSocialData })
	return nil
end

return React.memo(SduiDiscoveryDependencyUpdater)