local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local PeopleService = require(parent.PeopleService)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local useSignalState = SignalsReact.useSignalState

local LazyPersonRow = require(PeopleReactView.Components.List.LazyPersonRow)

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)

local Flags = PeopleService.getService("Flags")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout

local function MemoizedPersonRow(data)
	return React.useMemo(function()
		return (React.createElement(LazyPersonRow, {
			key = tostring(data.person.UserId),
			person = data.person,
			layoutOrder = data.index,
			scrollingFrameStore = data.scrollingFrameStore,
		}))
	end, { data.person.UserId, data.index, data.scrollingFrameStore })
end

local function buildPersonRows(signalState, current, current2, scrollingFrameStore)
	local children = {}
	local result = {}
	local v = 0

	if not next(current2) then
		for i, item in signalState do
			current2[item.UserId] = (i - 1) * math.floor(100_000 / #signalState)
		end
	end

	for i, person in signalState do
		if current[person.UserId] then
			children[person.UserId] = current[person.UserId]
			result[person.UserId] = current2[person.UserId]
			v = current2[person.UserId]
		else
			local midpoint = 0
			if i ~= 1 then
				local v2 = i + 1
				local item = 100_000

				while v2 <= #signalState do
					local userId = signalState[v2].UserId
					if current2[userId] then
						item = current2[userId]
						break
					end
					v2 += 1
				end

				midpoint = math.floor((v + item) / 2)
			end

			children[person.UserId] = React.createElement(MemoizedPersonRow, {
				person = person,
				index = midpoint,
				scrollingFrameStore = scrollingFrameStore,
			})
			result[person.UserId] = midpoint
			v = midpoint
		end
	end

	return children, result
end

local function PeopleList(props)
	local PeopleListStore = React.useMemo(function()
		return PeopleService.getService("PeopleListStore")
	end, {})

	local signalState = useSignalState(PeopleListStore.people)
	local ref = React.useRef(nil)

	local ref2 = React.useRef({})
	local ref3 = React.useRef({})

	ref2.current, ref3.current = buildPersonRows(signalState, ref2.current, ref3.current, props.scrollingFrameStore)
	local current = ref2.current

	return React.createElement(View, {
		tag = "size-full-0 auto-y col gap-small",
		LayoutOrder = if GetFFlagAddPeoplePageCardLayout() then props.LayoutOrder else 2,
	}, {
		PeopleList = React.createElement(View, {
			tag = "size-full-0 col gap-small auto-y",
			ref = ref,
		}, { current }),
	})
end

return React.memo(PeopleList)