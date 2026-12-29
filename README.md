# Perl-Web-Images

## Instructions for resize_images.pl

This script was made on Ubuntu Linux

Are your camera's image file sizes getting larger and larger and make page loading a little too slow?

Try this script ( resize_images.pl ) to resize your jpg and png images and bring back that quick page load to your web page.

Run this script before the perl-cgi-images.pl cgi script whose instructions are listed below... 

Place your photos (JPG, JPEG, PNG) and videos (MOV, MP4, WebM) in a public folder such as the following...

    /var/www/MySite.net/public_html/MyDirectory

Then place resize_images.pl in the same directory as your media.

Install ImageMagick for photo thumbnails and FFmpeg for video posters. You can omit FFmpeg if you don't need posters.

On Ubuntu or Debian Linux try the following...

    $ sudo apt install imagemagick ffmpeg

You can also build from source... see  https://imagemagick.org for instructions.

Try the following after installing imagemagick to see if your image type is supported.

        $ identify -version

Run the script from the public folder with permission to write there.

    $ cd /var/www/MySite.net/public_html/MyDirectory
    $ perl resize_images.pl

The script visits subdirectories and writes 400-pixel-high previews beside the originals. Reserve these names for generated files because the script overwrites them on each run.

- Photos larger than 1,000,000 bytes get a thumbnail such as `thumb_trip.jpg`.
- Videos of any size get a JPEG of the first frame. The poster for `trip.MOV` is `poster_trip.MOV.jpg` so that `trip.mp4` can have its own poster.

## Instructions for perl-cgi-images.pl

Try a demonstration of the cgi script here...[https://joelrader.net/cgi-bin/backgrounds/?sheet=1]

This script (perl-cgi-images.pl) is for someone (a photographer for example) who would like to display web pages of resized images paginated into separate sheets/pages.

Very good for sharing photos with family and friends.

This script requires a web server with a cgi-bin that runs Perl.  

Set `$gallery_dir` and `$gallery_url` in perl-cgi-images.pl to the same public folder on disk and on the web. You can also set the CGI environment variables `GALLERY_DIR` and `GALLERY_URL`. For example, the directory above would correspond to `https://MySite.net/MyDirectory`.

You may have to change permissions on image files with something like..

    $ sudo chmod 744 *.JPG

The gallery sorts photos and videos together by their original paths, ignoring case. Each takes one of the six places per sheet. To change the number, edit `$per_sheet`.

Give execute permission to the perl script.

    $ chmod 755 perl-cgi-images.pl 

Copy perl file "perl-cgi-images.pl" to "index.pl" so the script will function properly as index file.  Make sure you have your perl index.pl file name included with (DirectoryIndex index.html index.php index.pl) in config file if using the Apache Webserver
    
    $ cp perl-cgi-images.pl index.pl

See notes and other instructions in the Perl script.

Change html to taste and change Copyright/Copyleft to your own site.

Click a photo thumbnail to view the full-sized original.

The gallery lists all MOV, MP4 and WebM files in the public folder and its subdirectories, even when a poster is missing. The player uses the original video without transcoding. If your browser doesn't support the container or codec, use **Open original video** to access the file directly.

## Tests

Run `prove -v t` from the repository root. The poster generation test uses FFmpeg and skips when it is unavailable.
