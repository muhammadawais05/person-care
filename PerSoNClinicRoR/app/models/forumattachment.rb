require 'aws-sdk-s3'
class Forumattachment < ActiveRecord::Base
 attr_accessor :upload
	belongs_to :forums

	has_attached_file :forumupload,
		:url => "/system/:attachment/:id/:style/:basename.:extension",
  		:path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension"


	do_not_validate_attachment_file_type :forumupload

    def is_image?
        self.forums_content_type =~ %r(image)
    end

    def is_video?
        self.forums_content_type =~ %r(video)
    end

    def is_audio?
        self.forums_content_type =~ %r(audio)
    end


  def self.save(upload)
    #name = [upload]['filename'] 
    d =Time.now()
    date = d.strftime("%Y%m%d")   
    time = d.strftime("%H%M%S")  

    file_name = upload['datafile'].original_filename
    name = date+'_'+time+'_'+upload['datafile'].original_filename
    directory  = "#{Rails.root.to_s}/public/data"
    path = File.join(directory,name)
    File.open(path, "wb") { |f| f.write(upload['datafile'].read)}
    upload_file =  "#{Rails.root.to_s}/public/data/"+name
    s3 = Aws::S3::Resource.new(credentials: Aws::Credentials.new('AKIAJXDX4DXYXTQYOWPQ', 'Zfnw0bCfgpM4JhEpYKvtDiHT5RT+psmDMMFgNLN5'), region: 'us-west-2')
    obj = s3.bucket('media.output.bucket').object(name)
   obj.upload_file(upload_file)
   # obj.upload_file(upload_file, { acl: 'public-read' })
    File.delete("#{Rails.root.to_s}/public/data/#{name}")

    # create the file path
     #path = File.join(directory)
     # File.open(directory, 'w')
      #self.directorys = directory
    # write the file
    # File.open(directory, 'wb') do |file|   file << open(upload['datafile']).read end
    #File.open(directory, "wb") { |f| f.write(upload['datafile'].read)}
   #s = File.binread(upload['datafile'])
   #bits = s.unpack("B*")[0]
   
  end

def self.save_audio(upload)
 
    d =Time.now()
    date = d.strftime("%Y%m%d")   
    time = d.strftime("%H%M%S")  

    file_name = upload['audiofile'].original_filename
    name = date+'_'+time+'_'+upload['audiofile'].original_filename
    directory  = "#{Rails.root.to_s}/public/data"
    path = File.join(directory,name)
    #File.open(path, "wb") { |f| f.write(upload['audiofile'].read)}
     File.open(path, "w") { |f| f.write(upload['audiofile'].read.force_encoding('UTF-8'))}
    upload_file =  "#{Rails.root.to_s}/public/data/"+name
    s3 = Aws::S3::Resource.new(credentials: Aws::Credentials.new('AKIAJXDX4DXYXTQYOWPQ', 'Zfnw0bCfgpM4JhEpYKvtDiHT5RT+psmDMMFgNLN5'), region: 'us-west-2')
    obj = s3.bucket('media.output.bucket').object(name)
    obj.upload_file(upload_file)
    #obj.upload_file(upload_file, { acl: 'public-read' })
    File.delete("#{Rails.root.to_s}/public/data/#{name}")

end


 def self.save_video(upload)
    d =Time.now()
    date = d.strftime("%Y%m%d")   
    time = d.strftime("%H%M%S")  

    file_name = upload['videofile'].original_filename
    name = date+'_'+time+'_'+upload['videofile'].original_filename
    directory  = "#{Rails.root.to_s}/public/data"
    path = File.join(directory,name)
    #File.open(path, "wb") { |f| f.write(upload['audiofile'].read)}
    File.open(path, "w") { |f| f.write(upload['videofile'].read.force_encoding('UTF-8'))}
    upload_file =  "#{Rails.root.to_s}/public/data/"+name
    s3 = Aws::S3::Resource.new(credentials: Aws::Credentials.new('AKIAJXDX4DXYXTQYOWPQ', 'Zfnw0bCfgpM4JhEpYKvtDiHT5RT+psmDMMFgNLN5'), region: 'us-west-2')
    obj = s3.bucket('media.output.bucket').object(name)
    obj.upload_file(upload_file)
    #obj.upload_file(upload_file, { acl: 'public-read' })
    File.delete("#{Rails.root.to_s}/public/data/#{name}")
 end


def self.save_audio_test(upload)
    name = upload['audiofile'].original_filename
    #name = [upload]['filename'] 
    d =Time.now()
    date = d.strftime("%Y%m%d")   
    time = d.strftime("%H%M%S") 
    directory = 'https://dnxarei1wqhdd.cloudfront.net/'+upload['audiofile'].original_filename
     #directory  = "#{Rails.root.to_s}/public/data"
    # create the file path
   # puts @original_filename
   # puts Date.strftime("%Y%d%m")
    path = File.join(directory)
  # File.open(path, "w")
    #puts path
    # write the file
   #File.open(path, "w") { |f| f.write(upload['datafile'])}
   #if (content_type = 'image/jpg' or content_type = 'image/jpeg'  or content_type = 'image/png' or content_type = 'image/gif')
   #send_file "#{Rails.root}/public/data/#{path}", :x_sendfile => true 
   File.open(path, "w") { |f| f.write(upload['audiofile'].read.force_encoding('UTF-8'))}
   #s = File.binread(upload['datafile'])
   #bits = s.unpack("B*")[0]
   #File.open( path, 'wb') do|f|
   #   f.write(Base64.decode64(upload['datafile']))
   #end
  end
end
