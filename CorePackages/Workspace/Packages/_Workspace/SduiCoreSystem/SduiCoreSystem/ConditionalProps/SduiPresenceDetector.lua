local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConditionalPropTypes = require(SduiCoreSystem.ConditionalProps.SduiConditionalPropTypes)
local checkPresenceConditions = require(SduiCoreSystem.ConditionalProps.checkPresenceConditions)

local function SduiPresenceDetector(data)
	local allConditionalProps = data.allConditionalProps
	local setFailedPresencePropIndexes = data.setFailedPresencePropIndexes
	local dataStore = data.sduiContext.dataStore
	local getInGameFriendsByGame = dataStore.social.getInGameFriendsByGame

	React.useLayoutEffect(
		function()
			local v = {}

			local function checkConditions(p)
				local failedPresencePropIndexes = checkPresenceConditions(allConditionalProps, p)

				local found
				for k, failedPresencePropIndex in failedPresencePropIndexes do
					if (not not v[k]) ~= not not failedPresencePropIndex then
						found = true
						break
					end
				end
				if not found then
					for k, v2 in v do
						if (not not failedPresencePropIndexes[k]) ~= not not v2 then
							found = true
							break
						end
					end
				end
				if found then
					v = failedPresencePropIndexes
					setFailedPresencePropIndexes(failedPresencePropIndexes)
				end
			end

			checkConditions(getInGameFriendsByGame(false))

			return Signals.createEffect(function(p)
				checkConditions(getInGameFriendsByGame(p))
			end)
		end,
		{
			getInGameFriendsByGame,
			allConditionalProps,
			setFailedPresencePropIndexes,
		}
	)

	return nil
end

return React.memo(SduiPresenceDetector)