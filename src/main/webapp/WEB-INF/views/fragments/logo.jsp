<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<svg class="myclassroom-logo-svg" width="44" height="44"
	viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg"
	aria-hidden="true">
    <defs>
        <linearGradient id="brandCapGrad" x1="20" y1="20" x2="95" y2="75"
		gradientUnits="userSpaceOnUse">
            <stop offset="0%" stop-color="#2B5082" />
            <stop offset="100%" stop-color="#152946" />
        </linearGradient>
        <linearGradient id="brandPlayGrad" x1="45" y1="45" x2="80"
		y2="80" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stop-color="#6C95CB" />
            <stop offset="100%" stop-color="#1E3A63" />
        </linearGradient>
        <linearGradient id="brandBookTop" x1="15" y1="75" x2="105"
		y2="95" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stop-color="#6C95CB" />
            <stop offset="100%" stop-color="#2B5082" />
        </linearGradient>
    </defs>

    <!-- Top-Right Curved Swoosh -->
    <path d="M46 18 C74 5, 106 16, 111 40 C104 22, 76 13, 46 18 Z"
		fill="#3B6EB0" />

    <!-- Bottom-Left Curved Swoosh -->
    <path d="M22 98 C30 114, 58 117, 74 106 C56 112, 34 109, 22 98 Z"
		fill="#3B6EB0" />

    <!-- Graduation Cap (Mortarboard) -->
    <path d="M18 41 L58 24 L98 40 L58 55 L18 41 Z"
		fill="url(#brandCapGrad)" />
    <!-- Cap Left Tassel -->
    <rect x="22" y="42" width="3" height="17" rx="1.5" fill="#1E3A63" />
    <circle cx="23.5" cy="61" r="3" fill="#1E3A63" />
    <path
		d="M19.5 67 C19.5 63.5, 27.5 63.5, 27.5 67 L26.5 72 L20.5 72 Z"
		fill="#152946" />

    <!-- Cap Arch / Media Frame -->
    <path
		d="M36 49 L36 74 L41 76 L41 54 C53 48, 70 48, 80 54 L80 76 L85 74 L85 48 C71 42, 49 42, 36 49 Z"
		fill="url(#brandCapGrad)" />

    <!-- Center Play Triangle -->
    <path
		d="M54 53 C54 50.8, 56.5 49.5, 58.3 50.7 L71 59.2 C72.6 60.3, 72.6 62.7, 71 63.8 L58.3 72.3 C56.5 73.5, 54 72.2, 54 70 Z"
		fill="url(#brandPlayGrad)" />

    <!-- Open Book Upper Pages -->
    <path
		d="M16 83 C32 76, 48 79, 60 91 C72 79, 88 76, 104 83 L109 92 C91 84, 73 87, 60 100 C47 87, 29 84, 11 92 Z"
		fill="url(#brandBookTop)" />

    <!-- Open Book Lower Base -->
    <path
		d="M10 93 C28 86, 47 89, 60 102 C73 89, 92 86, 110 93 L113 98 C93 91, 74 94, 60 107 C46 94, 27 91, 7 98 Z"
		fill="#152946" />
</svg>
