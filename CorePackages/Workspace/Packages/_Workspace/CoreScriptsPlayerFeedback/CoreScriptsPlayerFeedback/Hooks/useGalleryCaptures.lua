local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)

local CaptureTypes = require(CoreScriptsPlayerFeedback.CaptureTypes)
local fetchGalleryCaptures = require(CoreScriptsPlayerFeedback.Utils.fetchGalleryCaptures)

local function useGalleryCaptures()
	local captures, setCaptures = React.useState({})
	local isLoading, setIsLoading = React.useState(false)
	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})
	local hasMore, setHasMore = React.useState(true)

	local callback = React.useCallback(function()
		local current = ref3.current
		if #current == 0 then
			return
		end
		local list = {}
		for i = 1, math.min(30, #current) do
			table.insert(list, current[i])
		end
		local current2 = {}
		for i = 31, #current do
			table.insert(current2, current[i])
		end
		ref3.current = current2
		setCaptures(function(p)
			local clone = table.clone(p)
			for _, item in list do
				table.insert(clone, item)
			end
			return clone
		end)
	end, {})

	local callback2 = React.useCallback(function()
		local current = ref2.current
		if current == nil or current.IsFinished then
			setHasMore(false)
			setIsLoading(false)
			return
		end
		setIsLoading(true)
		task.spawn(function()
			local gameId = game.GameId

			while #ref3.current == 0 do
				local success = pcall(function()
					current:AdvanceToNextPageAsync()
				end)
				if not success then
					setIsLoading(false)
					setHasMore(false)
					return
				end
				local currentPage = current:GetCurrentPage()
				for _, v in currentPage do
					if gameId == 0 or v.SourceUniverseId == gameId then
						table.insert(ref3.current, v)
					end
				end
				if current.IsFinished then
					break
				end
			end
			callback()
			setHasMore(#ref3.current > 0 or not current.IsFinished)
			setIsLoading(false)
		end)
	end, { callback })

	local load = React.useCallback(function()
		if ref.current or isLoading then
			return
		end
		ref.current = true
		setIsLoading(true)
		task.spawn(function()
			local current = fetchGalleryCaptures()
			if current == nil then
				setIsLoading(false)
				setHasMore(false)
				return
			end
			ref2.current = current
			local gameId = game.GameId

			repeat
				local currentPage = current:GetCurrentPage()
				for _, v in currentPage do
					if gameId == 0 or v.SourceUniverseId == gameId then
						table.insert(ref3.current, v)
					end
				end
			until #ref3.current >= 30 or current.IsFinished or not pcall(function()
				current:AdvanceToNextPageAsync()
			end)

			callback()
			setHasMore(#ref3.current > 0 or not current.IsFinished)
			setIsLoading(false)
		end)
	end, { isLoading, callback })

	local loadMore = React.useCallback(function()
		if isLoading then
			return
		end
		if #ref3.current > 0 then
			callback()
			local current = ref2.current
			setHasMore(#ref3.current > 0 or current ~= nil and not current.IsFinished)
			return
		end
		callback2()
	end, { isLoading, callback, callback2 })

	return {
		captures = captures,
		isLoading = isLoading,
		hasMore = hasMore,
		load = load,
		loadMore = loadMore,
	}
end

return useGalleryCaptures