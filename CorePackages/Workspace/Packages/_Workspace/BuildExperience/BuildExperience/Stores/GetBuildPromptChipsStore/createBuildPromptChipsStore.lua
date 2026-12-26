local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Signals = require(parent.Signals)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildFTUXChipInfiniteScroll = require(BuildExperience.Flags.FFlagBuildFTUXChipInfiniteScroll)
local promptChipsStatus = require(script.Parent.promptChipsStatus)

local PROMPT_CHIPS_STATUS = promptChipsStatus.PROMPT_CHIPS_STATUS

local function createBuildPromptChipsStore(player)
	local suggestions = if player ~= nil and player.requestSuggestions ~= nil
		then player.requestSuggestions
		else CreatorAgentChat.requestBuildSuggestions

	local signal, fn = Signals.createSignal({})

	local signal2, fn2 = Signals.createSignal(PROMPT_CHIPS_STATUS.Idle)

	local fn3
	local count = 0
	local v

	local function cancel() -- 3 equivalent calls inferred from this helper
		count += 1
		if fn3 ~= nil then
			fn3()
			fn3 = nil
		end
	end

	local function cacheContinuation(data, prompt: string)
		if data.cursor == nil then
			v = nil
		elseif data.seed == nil then
			warn("Build suggestions response has a cursor without a seed")
			v = nil
		else
			v = {
				prompt = data.prompt or prompt,
				seed = data.seed,
				cursor = data.cursor,
			}
		end
	end

	local function startRequest(p, callback, callback2): boolean
		cancel() -- inferred equivalent call

		local thisCount = count
		if callback ~= nil then
			callback()
		end
		fn2(PROMPT_CHIPS_STATUS.Loading)
		local result = suggestions(p)

		local done = false
		local effect = Signals.createEffect(function(p)
			local state = result.state(p)
			if done or state.status == "pending" then
				return
			end
			done = true
			callback2(state.status == "succeeded", state.result)
		end)

		if thisCount ~= count then
			effect()
			result.dispose()
			return false
		end
		fn3 = function()
			effect()
			result.dispose()
		end
		return true
	end

	local function requestChips(p, callback, callback2)
		if FFlagBuildFTUXChipInfiniteScroll then
			startRequest({
				prompt = p.prompt,
				selectedChip = if p.selectedChip ~= nil then p.selectedChip.value else nil,
			}, function()
				v = nil
				fn({})
			end, function(flag, data)
				if flag and data ~= nil then
					cacheContinuation(data, p.prompt)
					fn(data.chips)
					fn2(PROMPT_CHIPS_STATUS.Succeeded)
					if data.prompt ~= nil and callback ~= nil then
						callback(data.prompt)
					end
					if callback2 ~= nil then
						callback2(true)
					end
				else
					fn({})
					fn2(PROMPT_CHIPS_STATUS.Failed)
					if callback2 ~= nil then
						callback2(false)
					end
				end
			end)
		else
			cancel() -- inferred equivalent call

			local thisCount = count
			fn2(PROMPT_CHIPS_STATUS.Loading)

			local result = suggestions({
				prompt = p.prompt,
				selectedChip = if p.selectedChip ~= nil then p.selectedChip.value else nil,
			})

			local done = false
			local effect = Signals.createEffect(function(p)
				local state = result.state(p)
				if done or state.status == "pending" then
					return
				end
				done = true

				local result2 = state.result
				if state.status == "succeeded" and result2 ~= nil then
					fn(result2.chips)
					fn2(PROMPT_CHIPS_STATUS.Succeeded)
					if result2.prompt ~= nil and callback ~= nil then
						callback(result2.prompt)
					end
					if callback2 ~= nil then
						callback2(true)
					end
				else
					fn({})
					fn2(PROMPT_CHIPS_STATUS.Failed)
					if callback2 ~= nil then
						callback2(false)
					end
				end
			end)

			if thisCount ~= count then
				effect()
				result.dispose()
				return
			end
			fn3 = function()
				effect()
				result.dispose()
			end
		end
	end

	local function requestNextPage(callback)
		if v == nil or signal2() == PROMPT_CHIPS_STATUS.Loading then
			return false
		end

		local v2 = v
		return startRequest(
			{
				prompt = v2.prompt,
				seed = v2.seed,
				cursor = v2.cursor,
			},
			nil,
			function(flag, data)
				if flag and data ~= nil then
					local clone = table.clone(signal())
					for _, chip in data.chips do
						table.insert(clone, chip)
					end
					cacheContinuation(data, v2.prompt)
					fn(clone)
				end
				fn2(PROMPT_CHIPS_STATUS.Succeeded)
				if callback ~= nil then
					callback(flag and data ~= nil)
				end
			end
		)
	end

	local function reset()
		cancel() -- inferred equivalent call
		if FFlagBuildFTUXChipInfiniteScroll then
			v = nil
		end
		fn({})
		fn2(PROMPT_CHIPS_STATUS.Idle)
	end

	return {
		getChips = signal,
		getStatus = signal2,
		requestChips = requestChips,
		requestNextPage = requestNextPage,
		reset = reset,
	}
end

return createBuildPromptChipsStore