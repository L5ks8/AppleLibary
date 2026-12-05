export default {
	name: "glass-ui",
	main: "src/index.js",
	compatibility_date: "2026-12-05",
	workers_dev: true,
	preview_urls: false,
	observability: {
		enabled: true,
		logs: {
			enabled: true,
			head_sampling_rate: 1,
		},
		traces: {
			enabled: true,
			head_sampling_rate: 0.05,
		},
	},
};
