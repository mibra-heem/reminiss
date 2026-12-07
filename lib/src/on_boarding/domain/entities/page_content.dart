import 'package:equatable/equatable.dart';
import 'package:reminiss/core/app/resources/media_res.dart';

class PageContent extends Equatable{

  const PageContent({
    required this.asset,
    required this.title,
    required this.description,
  });

  const PageContent.first() : this(
    asset: MediaRes.coupleTakingASelfie,
    title: 'Brand new curriculum',
    description: 'This is the first flutter project using bloc with '
    'clean architecture',
  );

  const PageContent.second() : this(
    asset: MediaRes.location,
    title: 'Brand a fun atmosphere',
    description: 'This is the first flutter project using bloc with '
    'clean architecture',
  );

  const PageContent.third() : this(
    asset: MediaRes.camera,
    title: 'Easy to join the lesson',
    description: 'This is the first flutter project using bloc with '
    'clean architecture',
  );

  final String asset;
  final String title;
  final String description;

  @override
  List<Object?> get props => [asset, title, description];
  

}
