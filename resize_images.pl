#!/usr/bin/env perl

# File name: resize_images.pl
# Create photo thumbnails and video posters
# By Joel Rader  echophotographic@gmail.com
# Run from the gallery directory to include its subdirectories.

use strict;
use warnings;
use diagnostics;

use File::Find qw(find);

# Adjust the minimum photo size here. Videos can be any size.
my $bigfile = 1000000;

# File::Find visits each directory, so output stays beside the original.
find(\&make_thumbnail, '.');

sub make_thumbnail {
        my $name = $_;
        return if -l $name || !-f $name;
        # Change foldernametoskip to exclude a directory.
        return if $File::Find::name =~ /foldernametoskip/;

        if ($name =~ /\.(?:mov|mp4|webm)\z/i) {
                # Keep the video extension so clip.MOV and clip.mp4 don't collide.
                my $poster = "poster_$name.jpg";
                my $status = system('ffmpeg', '-nostdin', '-loglevel', 'error', '-y',
                        '-i', "./$name", '-map', '0:V:0', '-frames:v', '1',
                        '-vf', 'scale=-2:400', '-update', '1', '-atomic_writing', '1', $poster);
                if ($status == 0 && -s $poster) {
                        print "Made poster from $File::Find::name\n";
                } else {
                        warn "Could not create poster for $File::Find::name\n";
                }
                return;
        }

        return unless $name =~ /\.(?:jpe?g|png)\z/i;
        return if $name =~ /^thumb_/ || $name =~ /^poster_.*\.(?:mov|mp4|webm)\.jpg\z/i;
        return unless -s $name > $bigfile;

        if (system('convert', "./$name", '-resize', 'x400', "thumb_$name") == 0) {
                print "Made thumb from $File::Find::name\n";
        } else {
                warn "Could not create thumbnail for $File::Find::name\n";
        }
}
