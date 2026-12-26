local HttpService = game:GetService("HttpService")

local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local Signals = require(parent.Signals)

local function newSessionId(): string -- 2 equivalent calls inferred from this helper
	return HttpService:GenerateGUID(false):lower()
end

local v = ""
local signal, fn = Signals.createSignal(nil)

local HomePageSession = {}

function HomePageSession:Get()
	if v == "" then
		v = newSessionId() -- inferred equivalent call
	end
	return v
end

function HomePageSession:Refresh()
	v = newSessionId() -- inferred equivalent call
	return v
end

function HomePageSession:Adopt(text: string): boolean
	if text == "" then
		return false
	end
	v = text:lower()
	return true
end

function HomePageSession:Commit(requestId: string?): boolean
	local sessionId = self:Get()
	local result = signal(false)
	if result ~= nil and result.sessionId == sessionId then
		return false
	end

	fn({ sessionId = sessionId, requestId = requestId })
	return true
end

function HomePageSession:GetCommitted()
	return signal(false)
end

function HomePageSession:GetCommittedSignal()
	return signal
end

return HomePageSession