local HttpService = game:GetService("HttpService")

local Signals = require(script:FindFirstAncestor("ChatUIPrimitives").Parent.Signals)
local PlainTextContentModel = require(script.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PresetContentModel = require(script.Parent.Parent.ContentKinds.Preset.PresetContentModel)
local EmojiContentModel = require(script.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)
local MessageEnvelopeModel = require(script.Parent.Parent.MessageEnvelopeModel)
local MessageModel = require(script.Parent.Parent.MessageModel)
local Types = require(script.Parent.Parent.Types)

local senderPool = table.freeze({
	{ userId = "1", displayName = "Roblox" },
	{
		userId = "156",
		displayName = "Builderman",
	},
})

local function incomingPlainText(text: string) -- 12 equivalent calls inferred from this helper
	return {
		kind = "plainText",
		text = text,
	}
end

local function incomingPreset(presetId: string, displayText: string) -- 2 equivalent calls inferred from this helper
	return {
		kind = "preset",
		presetId = presetId,
		displayText = displayText,
	}
end

local function incomingEmoji(emojiId: string, unicode: string) -- 1 equivalent call inferred from this helper
	return {
		kind = "emoji",
		emojiId = emojiId,
		unicode = unicode,
	}
end

local incomingLines = table.freeze({
	"Switching to Bright blue, red team is stacked",
	"Who just bloxxed me off the tower??",
	"12 KOs and still top of the leaderboard, come get me",
	"gg! Sending you a friend request",
	"Where is everyone? The map is empty",
	"/regen the bridge is gone again",
	"Anyone on yellow want to team up?",
	"Got bloxxed by my own rocket lol",
	"Meet at the middle tower, bring a sword",
	"Friend request sent, let's run it back",
	"Changing teams, green has nobody",
	"Who keeps blowing up the house? /regen",
})

local incomingContents = table.freeze({
	incomingPlainText(incomingLines[1]), -- inferred equivalent call
	incomingPlainText(incomingLines[2]), -- inferred equivalent call
	incomingPlainText(incomingLines[3]), -- inferred equivalent call
	incomingPlainText(incomingLines[4]), -- inferred equivalent call
	incomingPlainText(incomingLines[5]), -- inferred equivalent call
	incomingPlainText(incomingLines[6]), -- inferred equivalent call
	incomingPlainText(incomingLines[7]), -- inferred equivalent call
	incomingPlainText(incomingLines[8]), -- inferred equivalent call
	incomingPlainText(incomingLines[9]), -- inferred equivalent call
	incomingPlainText(incomingLines[10]), -- inferred equivalent call
	incomingPlainText(incomingLines[11]), -- inferred equivalent call
	incomingPlainText(incomingLines[12]), -- inferred equivalent call
	incomingPreset("hello", "Hello"), -- inferred equivalent call
	incomingPreset("gg", "gg"), -- inferred equivalent call
	incomingEmoji("party-popper", "🎉"), -- inferred equivalent call
})

local function acceptedSendOf(p)
	local content = p.contents[1]
	if content == nil then
		return nil
	end
	local draft = PlainTextContentModel.getDraft(content)
	if draft ~= nil then
		if draft.text == "" then
			return nil
		end
		return {
			kind = "plainText",
			text = draft.text,
		}
	end
	local draft2 = PresetContentModel.getDraft(content)
	if draft2 ~= nil then
		if draft2.presetId == "" or draft2.displayText == "" then
			return nil
		end
		return {
			kind = "preset",
			presetId = draft2.presetId,
			displayText = draft2.displayText,
		}
	end
	local draft3 = EmojiContentModel.getDraft(content)
	if draft3 ~= nil then
		if draft3.emojiId == "" or draft3.unicode == "" then
			return nil
		end
		return {
			kind = "emoji",
			emojiId = draft3.emojiId,
			unicode = draft3.unicode,
		}
	end
	return nil
end

local function create(userId: string, data)
	local author = {
		userId = userId,
		displayName = "You",
	}

	local random = Random.new()
	local function nextInteger(min: number, max: number): number -- 1 equivalent call inferred from this helper
		local random2 = if data then data.random else nil
		if random2 then
			return random2:NextInteger(min, max)
		end
		return random:NextInteger(min, max)
	end
	local function pick(list) -- 3 equivalent calls inferred from this helper
		return list[nextInteger(1, #list)] -- inferred equivalent call
	end

	local signal, fn = Signals.createSignal({})
	local threadSet = {}

	local timestamp = 0
	local function nowMs() -- 2 equivalent calls inferred from this helper
		local getNowMs = if data then data.getNowMs else nil
		if getNowMs then
			return getNowMs()
		end
		return DateTime.now().UnixTimestampMillis
	end

	local function appendEnvelope(p) -- 2 equivalent calls inferred from this helper
		local clone = table.clone(signal(false))
		table.insert(clone, p)
		fn(clone)
	end

	local function nextTimestamp() -- 3 equivalent calls inferred from this helper
		timestamp = math.max(nowMs(), timestamp + 1) -- inferred equivalent call
		return timestamp
	end

	local function messageFromText(p: string, author, sentAtUnixMilliseconds: number?) -- 1 equivalent call inferred from this helper
		return MessageModel.fromPlainText(p, {
			sentAtUnixMilliseconds = sentAtUnixMilliseconds or nextTimestamp(), -- inferred equivalent call
			author = author,
		})
	end

	local function messageFromAcceptedSend(data, author, sentAtUnixMilliseconds: number?)
		local v = {
			sentAtUnixMilliseconds = sentAtUnixMilliseconds or nextTimestamp(), -- inferred equivalent call
			author = author,
		}
		if data.kind == "preset" then
			return MessageModel.fromPreset(data.presetId, data.displayText, v)
		end
		if data.kind == "emoji" then
			return MessageModel.fromEmoji(data.emojiId, data.unicode, v)
		end
		return MessageModel.fromPlainText(data.text, v)
	end

	local function appendMessage(message) -- 2 equivalent calls inferred from this helper
		appendEnvelope(MessageEnvelopeModel.incoming(message)) -- inferred equivalent call
	end

	appendMessage(messageFromText("Welcome to Crossroads! Type /regen if someone wrecks the map.", pick(senderPool))) -- inferred equivalent call

	local function replaceEnvelope(guid: string, callback)
		local result = signal(false)
		local clone = table.clone(result)
		for k, v in result do
			if v.stableId == guid then
				clone[k] = callback(v)
				fn(clone)
				return
			end
		end
	end

	local function sendMessageDraft(p)
		local data2 = acceptedSendOf(p)
		if data2 == nil then
			return
		end

		local guid = HttpService:GenerateGUID(false)
		local timestamp = nextTimestamp() -- inferred equivalent call
		local deliveryOutcome = if data then data.deliveryOutcome else nil
		local deliveryDelaySeconds = if data then data.deliveryDelaySeconds else nil
		appendEnvelope(MessageEnvelopeModel.sending(guid, p, author, timestamp)) -- inferred equivalent call

		local thread
		local function resolveDelivery()
			threadSet[thread] = nil
			replaceEnvelope(guid, function(data)
				if data.direction ~= "outgoing" or data.payload.kind ~= "draft" or data.delivery.state ~= "sending" then
					return data
				end

				local max = math.max(nowMs(), data.delivery.attemptedAtUnixMilliseconds) -- inferred equivalent call
				if deliveryOutcome == "fail" then
					return MessageEnvelopeModel.failed(data, max)
				end
				return MessageEnvelopeModel.acknowledged(
					data,
					messageFromAcceptedSend(data2, author, timestamp),
					max
				)
			end)
		end
		if deliveryDelaySeconds ~= nil then
			thread = task.delay(deliveryDelaySeconds, resolveDelivery)
		else
			thread = task.defer(resolveDelivery)
		end
		threadSet[thread] = true
	end

	local function pushIncoming() -- 1 equivalent call inferred from this helper
		local data = pick(incomingContents) -- inferred equivalent call
		local author = pick(senderPool) -- inferred equivalent call
		appendMessage(messageFromAcceptedSend(data, author)) -- inferred equivalent call
	end

	local function startIncomingTraffic()
		local flag = false
		local thread

		local function scheduleNext() -- 1 equivalent call inferred from this helper
			thread = task.delay(2, function()
				thread = nil
				if flag then
					return
				end
				pushIncoming() -- inferred equivalent call
				scheduleNext()
			end)
		end
		scheduleNext() -- inferred equivalent call

		return function()
			flag = true
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
		end
	end

	local function destroy()
		for thread in threadSet do
			task.cancel(thread)
		end
		table.clear(threadSet)
	end

	return {
		getMessageEnvelopes = signal,
		sendMessageDraft = sendMessageDraft,
		startIncomingTraffic = startIncomingTraffic,
		destroy = destroy,
	}
end

return {
	create = create,
	incomingIntervalSeconds = 2,
	senderPool = senderPool,
	welcomeText = "Welcome to Crossroads! Type /regen if someone wrecks the map.",
	incomingLines = incomingLines,
	incomingContents = incomingContents,
}