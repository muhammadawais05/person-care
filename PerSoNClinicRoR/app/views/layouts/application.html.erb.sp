<!DOCTYPE html>
<html>
	<head>
		<title>PerSoN</title>
		<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
		<%= stylesheet_link_tag    "application", media: "all", "data-turbolinks-track" => true %>
		<%= javascript_include_tag "application", "data-turbolinks-track" => true %>
		<link href='http://fonts.googleapis.com/css?family=Roboto:500,900italic,900,400italic,100,700italic,300,700,500italic,100italic,300italic,400' rel='stylesheet' type='text/css'>
		<%= csrf_meta_tags %>

	</head>
	
		
		<% if user_signed_in? %>
		<body>
			<%= growlyflash_static_notices %>
			<%= render partial: "layouts/top_navbar" %>
			<%= render partial: "layouts/side_navbar" %>

			<div id="content" >
				<div id="spinnerContainer"></div>
				<%= yield %>
			</div>
		</body>
		<% else %>
		<body id="login">
			<%= growlyflash_static_notices %>
			<div class="container">
				<%= yield %>
			</div>
			<footer><%= image_tag "login-footer.png" %></footer>
		</body>
		<% end %>
	
</html>