<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">

	<%-- Bootstrap 5.3 CSS --%>
		<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"
			integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">

		<%-- FontAwesome 6 --%>
			<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet"
				crossorigin="anonymous" referrerpolicy="no-referrer">

			<%-- Google Fonts: Inter --%>
				<link rel="preconnect" href="https://fonts.googleapis.com">
				<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
				<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
					rel="stylesheet">

				<%-- Custom stylesheet (Cache buster added for debugging) --%>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css?v=3">
					<meta name="csrf-token" content="<c:out value='${csrfToken}'/>">
					<script src="${pageContext.request.contextPath}/static/js/csrf.js" defer></script>

					<%-- Bootstrap 5.3 JS Bundle (deferred) --%>
						<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"
							integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz"
							crossorigin="anonymous" defer></script>