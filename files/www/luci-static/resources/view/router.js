'use strict';
'require view';

return view.extend({
	render: function() {
		return '<iframe src="/router.html" style="width:100%;height:calc(100vh - 160px);border:0;background:#0b0f16"></iframe>';
	}
});
