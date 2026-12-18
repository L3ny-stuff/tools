-- Sample data belongs to the application. Profiles remember the cursor only.
local Validate=require(script.Parent.Parent.Modules.Validate)
local View=require(script.Parent.Parent.Views.LineChart)
local Chart={}
function Chart.create(window,section,options)
	Validate.options(options,"LineChart",true)
	local series={}
	local n
	local limit=options.limit or 64
	assert(type(limit)=="number" and limit%1==0 and limit>=2 and limit<=256,"Use a history limit from 2 to 256")
	local function checked(data)
		assert(type(data)=="table" and #data>=1 and #data<=4,"Supply 1 to 4 lines")
		local values={}
		for i=1,#data do
			local item=data[i]
			Validate.text(item.name,options.text)
			assert(not item.color or typeof(item.color)=="Color3","Expected Color3")
			local list=item.values
			assert(type(list)=="table" and #list>=2 and #list<=limit and #list==#data[1].values,"Use equal series lengths")
			local copy={}
			for j=1,#list do copy[j]=Validate.number(list[j],item.name) end
			values[i]={name=item.name,values=copy,color=item.color}
		end
		return values
	end
	local function valid(x)
		assert(Validate.number(x,options.text)>=0 and x<=1,"Cursor range is 0 to 1")
	end
	local cursor=options.default or 1
	valid(cursor)
	series=checked(options.series)
	n=#series[1].values
	local row=section:row(options,220,"LineChart")
	row.validateSelection=valid
	local draw,marker=View(window,row,options)
	function row:getValue() return self.value end
	function row:sample(x)
		valid(x)
		local k=1+x*(n-1)
		local i=math.min(n-1,math.floor(k))
		local output={}
		for j,item in ipairs(series) do
			local v=item.values
			output[j]=v[i]+(k-i)*(v[i+1]-v[i])
		end
		return output
	end
	function row:set(x,silent)
		valid(x) cursor=x marker(x,self:sample(x)) self:commit(x,silent)
	end
	function row:setSeries(data)
		series=checked(data) n=#series[1].values
		draw(series) marker(cursor,self:sample(cursor))
	end
	function row:append(values)
		assert(type(values)=="table" and #values==#series,"Supply one value per line")
		for i=1,#series do Validate.number(values[i],options.text) end
		for i,item in ipairs(series) do
			if n==limit then table.remove(item.values,1) end
			table.insert(item.values,values[i])
		end
		n=math.min(limit,n+1)
		draw(series) marker(cursor,self:sample(cursor))
	end
	draw(series) row:set(cursor,true)
	return row
end
return Chart
