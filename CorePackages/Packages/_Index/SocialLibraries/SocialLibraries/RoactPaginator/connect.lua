local RoactPaginator = script:FindFirstAncestor("RoactPaginator")
local fetchInitSymbol = require(RoactPaginator.fetchInitSymbol)
local fetchWithCursorSymbol = require(RoactPaginator.fetchWithCursorSymbol)
local loadNextSymbol = require(RoactPaginator.loadNextSymbol)
local loadPreviousSymbol = require(RoactPaginator.loadPreviousSymbol)
local Logger = require(RoactPaginator.Logger)

local dependencies = require(RoactPaginator.Parent.dependencies)
local Roact = dependencies.Roact
local Cryo = dependencies.Cryo
local GenericPagination = dependencies.GenericPagination

local function formatMessage(list, options): string -- 1 equivalent call inferred from this helper
	return table.concat(list, "\n"):format(unpack(options or {}))
end

local function connect(callback)
	assert(callback and type(callback) == "function", "RoactPaginator.connect: parameters expected to be a function")
	local traceback = debug.traceback()

	return function(p)
		if p == nil then
			local message = formatMessage({ -- inferred equivalent call
				"connect returns a function that must be passed a component.",
				"Check the connection at:",
				"%s",
			}, { traceback })
			error(message, 2)
		end

		local text = ("PaginatorConnection(%s)"):format(tostring(p))

		local extended = Roact.Component:extend(text)

		function extended:init()
			local result = callback()
			assert(result, "RoactPaginator.connect: Expected parameters to return an object")

			self.paginator = GenericPagination.new({
				pageSize = result.pageSize,
				fetchInit = self.props[fetchInitSymbol],
				fetchWithCursor = self.props[fetchWithCursorSymbol],
			})
		end

		function extended:render()
			local joined = Cryo.Dictionary.join(self.props, {
				[loadNextSymbol] = function()
					if self.paginator:isFetching() then
						return
					end

					self.paginator:getNext():catch(function(err)
						Logger:error("Could not getNext. Got error: {}", err)
					end)
				end,
				[loadPreviousSymbol] = function()
					if self.paginator:isFetching() then
						return
					end

					self.paginator:getPrevious():catch(function(err)
						Logger:error("Could not getPrevious. Got error: {}", err)
					end)
				end,
			})

			return Roact.createElement(p, joined)
		end

		return extended
	end
end

return connect