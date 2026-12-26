local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local GetMusicStore = require(MomentsCreation.Stores.GetMusicStore)
local Music = require(MomentsCreation.Types.Music)

local function useMusicInfo(key: number?)
	local musicStore = GetMusicStore()

	local state, setState = React.useState(musicStore.getInfoMap(false))
	React.useEffect(function()
		return Signals.createEffect(function(p)
			setState(musicStore.getInfoMap(p))
		end)
	end, { musicStore })
	local v = if key ~= nil then state[key] else nil

	React.useEffect(function()
		if key ~= nil and v == nil then
			musicStore.fetchInfo(key)
		end
	end, { key, v, musicStore })

	return v
end

return useMusicInfo