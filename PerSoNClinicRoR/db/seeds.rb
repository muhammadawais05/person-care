include ApplicationHelper

puts("================AccountStatus====================")
["Active", "Deactive", "Deleted"].each do |as|
   AccountStatus.where(:name => as).first_or_create
end

puts("================DefaultAdmin====================")
dadmin = User.where(email: "person@person.com").first
active = AccountStatus.where(:name => "Active").first.id
if dadmin.blank?
  User.create! :email=>"person@person.com", :password => "person123", :password_confirmation => "person123", :screen_name => "person_admin", :account_status_id => active, :is_admin => true
end

puts("================Role====================")
["Patient", "Support Member"].each do |r|
   Role.where(:name => r).first_or_create
end

puts("================RelationshipType====================")
["Friend", "Coworker", "Son", "Daughter", "Wife", "Husband", "Mother", "Father", "Other"].each do |rt|
   RelationshipType.where(:name => rt).first_or_create
end

puts("================ThreatLevel====================")
[["Low Threat", 0], ["Medium Threat", 1], ["High Threat", 2]].each do |data|
   ThreatLevel.where(:description => data[0], :threat_value => data[1]).first_or_create
end

puts("================DrugType====================")
[["Cigarette", "Piece"]].each do |data|
   DrugType.where(:name => data[0], :unit_of_measurement => data[1]).first_or_create
end

puts("================QuitReason====================")
["My significant other/family/friends want me to quit.", 
	"A family member will have an easier time quitting if I’m not smoking around them.", 
	"I want to be able to sit through a meal/show/movie/wedding/party without having to leave and go outside.", 
	"I want to be a good role model for my kids.", 
	"I don’t want to expose my pets to second hand smokeanymore.",
	"I don’t want my clothes and hair to smell.",
	"I don’t want to have to talk through a hole in my neck one day.",
	"I want to live to see my grandchildren grow up.",
	"I don’t want to get premature wrinkles.",
	"I want to be able to exercise without losing my breath.",
	"I want to reduce my risk of heart disease/cancer/COPD/vision loss.",
	"I want to live longer.",
	"I want to save money.",
	"I am pregnant/ my partner is pregnant.",
	"I want to have a better sex life.",
	"I want to improve my sense of taste and smell.",
	"I don’t want to ruin any more of my clothes with burns and holes.",
	"I think other people have a lower opinion of me because I smoke.",
	"I am done with smoking and ready to quit.",
	"I don’t want to be perceived as weak."
	].each do |data|
   QuitReason.where(:name => data).first_or_create
end

puts("================GoalMethod====================")
[	"Cut out 25% each week",
	"Cut out 1 cig/day",
	"Pick quit date and drop my cig use evenly",
	"Cut out 1 cig a week",
	"Drop down all at once"
].each do |data|
   GoalMethod.where(:name => data).first_or_create
end

puts("================Journal====================")

AnswerType.where(name: "choice").first_or_create
answer_choice = ["0", "1", "2"]
[ 	"How well did you meet your goal today?",
	"How confident are you that you will meet your goal tomorrow?",
	"How committed are you to continuing to try and reach your goal?"
].each do |question|
	jq = JournalQuestion.where(question_text: question, answer_type_id: AnswerType.first.id).first_or_create
	answer_choice.each do |choice|
		AnswerChoice.where(journal_question_id: jq.id, choice_text: choice).first_or_create
	end
end

puts("================responsetext====================")
texts = responsetext
texts.each do |key, val|
	Responsetext.where(keyword: val["keyword"],  response: val["response"]).first_or_create
end

puts("================textmessage====================")
texts = textmessage
texts.each do |key, val|
	Textmessage.where(text: val["text"],  type: val["type"]).first_or_create
end

puts("================ActivityType====================")
["New Post", "Comment", "Like"].each do |data|
   ActivityType.where(:activity_type => data).first_or_create
end
