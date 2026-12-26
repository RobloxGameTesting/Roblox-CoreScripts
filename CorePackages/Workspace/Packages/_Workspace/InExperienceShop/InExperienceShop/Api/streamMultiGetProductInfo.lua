local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local getProductInfo = require(script.Parent.getProductInfo)
local multiGetProductInfo = require(script.Parent.multiGetProductInfo)

local function streamMultiGetProductInfo(requests, p)
	local count = #requests
	if count == 0 then
		return Promise.resolve({})
	end

	local list = table.create(count)
	local count2 = 0

	return Promise.new(function(resolve)
		for i, request in ipairs(requests) do
			getProductInfo(request.id, request.infoType)
				:andThen(function(value)
					return { request = request, ok = true, value = value }
				end)
				:catch(function(err)
					return { request = request, ok = false, err = err }
				end)
				:andThen(function(p2)
					list[i] = p2
					p.onResult(p2)
					count2 += 1
					if count2 == count then
						resolve(list)
					end
				end)
		end
	end)
end

return streamMultiGetProductInfo