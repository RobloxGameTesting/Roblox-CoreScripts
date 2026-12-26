local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local MessageBus = require(parent2.MessageBus).MessageBus
local t = require(parent2.t)
local Cryo = require(parent2.Cryo)
local default = require(parent2.LoggingProtocol).default

local GameProtocolTypes = require(script.Parent.GameProtocolTypes)

local GetFFlagMoveLuaExpLaunchBegin = require(script.Parent.Flags.GetFFlagMoveLuaExpLaunchBegin)

local strictInterface = t.strictInterface({
	placeId = t.optional(t.number),
	userId = t.optional(t.number),
	accessCode = t.optional(t.string),
	gameInstanceId = t.optional(t.string),
	linkCode = t.optional(t.string),
	referralPage = t.optional(t.string),
	launchData = t.optional(t.string),

	eventId = t.optional(t.string),

	referredByPlayerId = t.optional(t.number),

	joinAttemptOrigin = t.optional(t.string),

	joinAttemptId = t.string,
})

local function checkRequiredParams(p)
	return p.placeId or p.userId
end

local GameProtocol = {
	GAME_LAUNCH_DESCRIPTOR = {
		mid = MessageBus.getMessageId("Game", "launch"),
		validateParams = t.intersection(strictInterface, checkRequiredParams),
	},
}
GameProtocol.__index = GameProtocol

function GameProtocol.new()
	return setmetatable({ subscriber = MessageBus.Subscriber.new() }, GameProtocol)
end

function GameProtocol.launchGame(p, state, joinAttemptOrigin: string?, callback)
	if type(state.placeId) == "string" then
		state.placeId = tonumber(state.placeId)
	end
	if type(state.userId) == "string" then
		state.userId = tonumber(state.userId)
	end

	local joinAttemptId = if state.joinAttemptId ~= nil then state.joinAttemptId else HttpService:GenerateGUID(false)
	state = Cryo.Dictionary.join(state, {
		joinAttemptId = joinAttemptId,
		joinAttemptOrigin = if joinAttemptOrigin ~= nil then joinAttemptOrigin else state.joinAttemptOrigin,
	})

	if callback then
		callback(joinAttemptId)
	end

	if GetFFlagMoveLuaExpLaunchBegin() then
		default:logEvent("experience_launch_begin")
	end

	MessageBus.publish(p.GAME_LAUNCH_DESCRIPTOR, state)
end

GameProtocol.default = GameProtocol.new()

return GameProtocol