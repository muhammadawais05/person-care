class FirebaseNotifier
  BASE_URI = 'https://person-8f687-default-rtdb.firebaseio.com/'
  PRIVATE_KEY_FILE_PATH = '../../person-8f687-firebase-adminsdk-duhw0-294a576238.json'

  def initialize
    @client = Firebase::Client.new(BASE_URI, private_key_json_string)
  end

  def create_event path, value
    @client.set path, value
  end

  private
    def private_key_json_string
      File.open(PRIVATE_KEY_FILE_PATH).read
    end
end

