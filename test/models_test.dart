import 'package:flutter_test/flutter_test.dart';
import 'package:social_app/models/posts_model.dart';
import 'package:social_app/models/user_model.dart';

void main() {
  group('UserModel', () {
    final json = {
      'name': 'Eslam',
      'email': 'e@example.com',
      'uId': 'u1',
      'phone': '0100',
      'male': true,
      'image': 'img',
      'isEmailVerified': false,
      'bio': 'hi',
      'cover': null,
      'deviceToken': 'tok',
      'generalDetails': {'school': 'S', 'work': 'W'},
    };

    test('fromJson reads every field', () {
      final user = UserModel.fromJson(json);
      expect(user.name, 'Eslam');
      expect(user.uId, 'u1');
      expect(user.male, isTrue);
      expect(user.generalDetails?.school, 'S');
      expect(user.generalDetails?.work, 'W');
    });

    test('toMaP round-trips', () {
      final back = UserModel.fromJson(json).toMaP();
      expect(back['email'], 'e@example.com');
      expect(back['generalDetails'], containsPair('school', 'S'));
    });

    test('generalDetails is optional', () {
      final user = UserModel.fromJson({...json, 'generalDetails': null});
      expect(user.generalDetails, isNull);
      expect(user.toMaP()['generalDetails'], isNull);
    });
  });

  group('PostsModel', () {
    test('toMaP keeps the fields', () {
      final post = PostsModel(
        uId: 'u1',
        dateTime: 'now',
        text: 'hello',
        postImage: '',
        postId: 'p1',
      );
      final map = post.toMaP();
      expect(map['uId'], 'u1');
      expect(map['text'], 'hello');
      expect(map['postId'], 'p1');
    });
  });
}
