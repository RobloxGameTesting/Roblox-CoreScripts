local HttpService = game:GetService("HttpService")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local signal, fn = Signals.createSignal("")

local ChartsPageSession = {}

function ChartsPageSession:Get()
	local v = signal(false)
	if v == "" then
		v = HttpService:GenerateGUID(false)
		fn(v)
	end
	return v
end

function ChartsPageSession:Refresh(): string
	local guid = HttpService:GenerateGUID(false)
	fn(guid)
	return guid
end

function ChartsPageSession:GetSignal()
	return signal
end

return ChartsPageSession