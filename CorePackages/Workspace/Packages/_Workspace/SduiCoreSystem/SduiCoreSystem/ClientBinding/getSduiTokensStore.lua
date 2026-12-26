local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local FFlagLuaAppSduiFullTakeoverEnabled = require(parent.SharedFlags).FFlagLuaAppSduiFullTakeoverEnabled

local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiLogger = require(SduiCoreSystem.SduiLogger)

local function createSduiTokensStore()
	local signal, setTokens = Signals.createSignal(nil)

	local v = if FFlagLuaAppSduiFullTakeoverEnabled then {} else nil

	local function getAppPageTokensSignal(dict, key: string)
		local appPageTokensSignal = dict[key]
		if appPageTokensSignal == nil then
			local signal2, setOverride = Signals.createSignal(nil)
			local computed = Signals.createComputed(function(p)
				return signal2(p) or signal(p)
			end)
			appPageTokensSignal = { get = computed, setOverride = setOverride }
			dict[key] = appPageTokensSignal
		end
		return appPageTokensSignal
	end

	local function getTokens(p, p2: string)
		local tokens
		if FFlagLuaAppSduiFullTakeoverEnabled and v then
			tokens = getAppPageTokensSignal(v, p2).get(p)
		else
			tokens = signal(p)
		end
		if tokens == nil then
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.GetNilTokens,
				{ message = "Getting tokens before they were set" },
				p2
			)
		end
		return tokens
	end

	local function setTokensForAppPage(p: string, override)
		if not FFlagLuaAppSduiFullTakeoverEnabled or v == nil then
			return
		end
		getAppPageTokensSignal(v, p).setOverride(override)
	end

	return {
		getTokens = getTokens,
		setTokens = setTokens,
		setTokensForAppPage = setTokensForAppPage,
	}
end

local sduiTokensStore

local function getSduiTokensStore()
	if sduiTokensStore == nil then
		sduiTokensStore = createSduiTokensStore()
	end
	return sduiTokensStore
end

return getSduiTokensStore