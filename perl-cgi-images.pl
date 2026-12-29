#!/usr/bin/env perl

# File Name: perl-cgi-images.pl
# Perl CGI Script to Create Paginated Sheets of Photos and Videos
# Made for Photographers
# By Joel Rader echophotographic@gmail.com

use strict;
use warnings;
use diagnostics;

use File::Find qw(find);
use File::Spec;
use POSIX qw(ceil);

# Set these to the same public directory on disk and on the web.
my $gallery_dir = File::Spec->rel2abs($ENV{GALLERY_DIR} // '/var/www/YourSite.net/public_html/YourDirectory');
my $gallery_url = $ENV{GALLERY_URL} // 'https://YourSite.net/YourDirectory';
$gallery_url =~ s{/$}{};
my $per_sheet = 6;

# Sort photos and videos together by their original paths.
my %entries;
find(\&collect_media, $gallery_dir);
my @paths = sort { lc($a) cmp lc($b) || $a cmp $b } keys %entries;

print "Content-Type: text/html\n\n";
print "<!DOCTYPE html>\n";
print '<html lang="en">
	<head>

		<meta charset="UTF-8">
		<title> Your Title Here </title>

		<style>

		img.resize, video.resize {

                        height: 475px;
                        width: auto;
                        max-width: 100%;
                        object-fit: contain;
                        padding: 6px 6px;

                }

                .video {
                        display: inline-block;
                        vertical-align: top;
                }
		</style>

	</head>
	<body>
		<div style="text-align:center;">
		<h2 style="color:slategray;">Your Heading </h2>
		<h3 style="color:slategray;">Your Subheading</h3>

	<!--  Begin Sheet -->
';

getNumberOfSheets();
print "\t\n<br><br>\n\t";
getImagesPerSheet();
print "\t\n<br><br>\n\t";
getNumberOfSheets();

print "\n    <!-- End Sheet --> \n";

# Change copyright notice to your own site
print '<br><br><a style="font-size: small; color:slategray;" href="http://YourSite.net">Return to the homepage</a>. <br><br><span style="font-size:70%; color:slategray;">Copyleft 🄯 ; 2021 <a href="http://YourSite.net"> Your Name Here </a></span>';
print "</div></body>\n</html>";

sub media_url {
        my ($path) = @_;
        # Encode file names, keeping the directory separators.
        $path =~ s{([^A-Za-z0-9_./~-])}{sprintf '%%%02X', ord $1}ge;
        return "$gallery_url/$path";
}

sub collect_media {
        my $name = $_;
        return if -l $name || !-f $name;
        my $dir = File::Spec->abs2rel($File::Find::dir, $gallery_dir);
        my $prefix = $dir eq '.' ? '' : "$dir/";

        if ($name =~ /^thumb_(.+\.(?i:jpe?g|png))\z/) {
                my $path = $prefix . $1;
                my $original = media_url($path);
                my $thumb = media_url($prefix . $name);
                $entries{$path} = qq{<a href="$original"><img class="resize" src="$thumb" alt="$thumb"></a>};
        } elsif ($name =~ /\.(?:mov|mp4|webm)\z/i) {
                my $path = $prefix . $name;
                my $video = media_url($path);
                my $poster = "poster_$name.jpg";
                my $preview = -f $poster && -s $poster ? ' poster="' . media_url($prefix . $poster) . '"' : '';
                # Keep the link visible even when the browser cannot decode the video.
                $entries{$path} = qq{<div class="video"><video class="resize" controls playsinline preload="none"$preview src="$video"></video>}
                                . qq{<br><a href="$video">Open original video</a></div>};
        }
}

sub getNumberOfSheets {
        my $sheets = ceil(@paths / $per_sheet);
        for (my $i = 1; $i <= $sheets; $i++) {
                print '&nbsp;<a style="color:slategray;" href="./?sheet='.$i.'">Sheet '.$i.'</a> &nbsp;'."\n\t";
        }
}

sub getImagesPerSheet {
        my ($sheet) = ($ENV{QUERY_STRING} // '') =~ /(?:^|&)sheet=([1-9]\d*)(?:&|$)/;
        if (defined $sheet) {
                print "<p style=\"color:slategray;\"> Now Viewing Sheet $sheet </p> <br>";
        }
        my $start = (($sheet // 1) - 1) * $per_sheet;
        for (my $i = $start; $i < @paths && $i < $start + $per_sheet; $i++) {
                print $entries{$paths[$i]}, "\n";
        }
}
