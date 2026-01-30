import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_strings.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reparato_provider/models/user_model.dart';
import '../../models/service_model.dart';
import '../../providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

class ProviderProfileScreen extends ConsumerStatefulWidget {
  const ProviderProfileScreen({super.key});

  @override
  ConsumerState<ProviderProfileScreen> createState() =>
      _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends ConsumerState<ProviderProfileScreen> {
  bool _isSaving = false;

  void _showCategorySelection(AppUser user) async {
    final allCategories = ServiceCategory.getAllServices();
    final currentServices = user.providerProfile?.services ?? [];
    final currentPrices = user.providerProfile?.servicePrices ?? {};

    final selectedTypes = await showDialog<List<String>>(
      context: context,
      builder: (context) {
        List<String> tempSelected = List.from(currentServices);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Seleccionar Servicios'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allCategories.length,
                  itemBuilder: (context, index) {
                    final category = allCategories[index];
                    final typeString = category.type.toString().split('.').last;
                    final isSelected = tempSelected.contains(typeString);

                    return CheckboxListTile(
                      title: Text(category.name),
                      secondary: Text(category.icon),
                      value: isSelected,
                      activeColor: AppColors.primary,
                      onChanged: (value) {
                        setDialogState(() {
                          if (value == true) {
                            tempSelected.add(typeString);
                          } else {
                            tempSelected.remove(typeString);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, tempSelected),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirmar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selectedTypes != null) {
      setState(() => _isSaving = true);
      try {
        // Prepare new prices map, keeping existing ones and adding defaults for new ones
        final Map<String, double> newPrices = Map.from(currentPrices);
        for (final type in selectedTypes) {
          if (!newPrices.containsKey(type)) {
            final cat = allCategories.firstWhere(
              (c) => c.type.toString().split('.').last == type,
            );
            newPrices[type] = cat.basePrice;
          }
        }
        // Remove prices for services no longer selected
        newPrices.removeWhere((key, value) => !selectedTypes.contains(key));

        final updatedProfile =
            user.providerProfile?.copyWith(
              services: selectedTypes,
              servicePrices: newPrices,
            ) ??
            ProviderProfile(services: selectedTypes, servicePrices: newPrices);

        await ref
            .read(providerRepositoryProvider)
            .updateProviderProfile(user.uid, updatedProfile.toMap());

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Servicios actualizados correctamente'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar servicios: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  void _editServicePrice(AppUser user, ServiceCategory category) async {
    final typeString = category.type.toString().split('.').last;
    final currentPrice =
        user.providerProfile?.servicePrices[typeString] ?? category.basePrice;
    final controller = TextEditingController(
      text: currentPrice.toStringAsFixed(0),
    );

    final newPrice = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Precio para ${category.name}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Precio por hora',
              prefixText: '\$ ',
              suffixText: '/hr',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(controller.text);
                Navigator.pop(context, val);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Actualizar'),
            ),
          ],
        );
      },
    );

    if (newPrice != null && user.providerProfile != null) {
      setState(() => _isSaving = true);
      try {
        final newPrices = Map<String, double>.from(
          user.providerProfile!.servicePrices,
        );
        newPrices[typeString] = newPrice;

        // newPrices is used in updateServicePrices below

        await ref
            .read(providerRepositoryProvider)
            .updateServicePrices(user.uid, newPrices);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Precio actualizado correctamente')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar precio: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  void _editBio(AppUser user) async {
    final controller = TextEditingController(
      text: user.providerProfile?.bio ?? '',
    );

    final newBio = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar Descripción Pública'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText:
                  'Cuéntale a tus clientes sobre tu experiencia y servicios...',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (newBio != null) {
      setState(() => _isSaving = true);
      try {
        // newBio is used in updateBio below

        await ref.read(providerRepositoryProvider).updateBio(user.uid, newBio);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Descripción actualizada correctamente'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar descripción: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  void _uploadGalleryImage(AppUser user) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      setState(() => _isSaving = true);
      try {
        final File file = File(image.path);
        final Uint8List bytes = await file.readAsBytes();

        // Convert to Base64
        final String base64Image = base64Encode(bytes);

        // Check size (Firestore limit is 1MB total per document)
        // We really should compress or limit here, but for now we follow the Base64 request.
        // If the string is too long, we might need a warning.
        if (base64Image.length > 500000) {
          // ~500KB limit per image for safety
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'La imagen es demasiado grande. Por favor elige una más pequeña.',
                ),
              ),
            );
          }
          return;
        }

        final currentGallery = List<String>.from(
          user.providerProfile?.gallery ?? <String>[],
        );
        final newGallery = <String>[...currentGallery, base64Image];

        await ref
            .read(providerRepositoryProvider)
            .updateGallery(user.uid, newGallery);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Imagen añadida a la galería')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al procesar imagen: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  void _deleteGalleryImage(AppUser user, String imageString) async {
    setState(() => _isSaving = true);
    try {
      // For Base64, we only need to remove the string from the list in Firestore
      final currentGallery = List<String>.from(
        user.providerProfile?.gallery ?? <String>[],
      );
      currentGallery.remove(imageString);

      // currentGallery is used in updateGallery below

      await ref
          .read(providerRepositoryProvider)
          .updateGallery(user.uid, currentGallery);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Imagen eliminada de la galería')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al eliminar imagen: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _editAvatar(AppUser user) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null) {
      setState(() => _isSaving = true);
      try {
        final storageRef = FirebaseStorage.instance.ref().child(
          'users/${user.uid}/avatar.jpg',
        );

        final uploadTask = await storageRef.putFile(File(image.path));
        final downloadUrl = await uploadTask.ref.getDownloadURL();

        // Update photoUrl in main user document (not providerProfile)
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
              'photoUrl': downloadUrl,
              'updatedAt': FieldValue.serverTimestamp(),
            });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto de perfil actualizada')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar foto: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return _buildProfileView(user);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _buildProfileView(AppUser user) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          AppStrings.providerProfile,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        actions: [
          if (_isSaving)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          IconButton(
            onPressed: () => ref.read(authServiceProvider).signOut(),
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: 'Cerrar Sesión',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            _buildProfileHeader(user),
            const SizedBox(height: 32),
            _buildStatsRow(),
            const SizedBox(height: 32),
            _buildBioSection(user),
            const SizedBox(height: 32),
            _buildServicesSection(user),
            const SizedBox(height: 32),
            _buildAvailabilitySection(),
            const SizedBox(height: 32),
            _buildGallerySection(user),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AppUser user) {
    // Get summarized categories for display
    String categoryDisplay = 'No hay servicios seleccionados';
    if (user.providerProfile?.services.isNotEmpty == true) {
      final allCats = ServiceCategory.getAllServices();
      final selectedNames = allCats
          .where(
            (c) => user.providerProfile!.services.contains(
              c.type.toString().split('.').last,
            ),
          )
          .map((c) => c.name)
          .toList();
      categoryDisplay = selectedNames.join(' y ');
    }

    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
                user.photoUrl ?? 'https://i.pravatar.cc/150?u=${user.uid}',
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: InkWell(
                onTap: () => _editAvatar(user),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              user.displayName,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.verified, color: AppColors.primary, size: 18),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            categoryDisplay,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.visibility_rounded, size: 18),
          label: Text(AppStrings.publicPreview),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              '4.8',
              'Estrellas',
              Icons.star_rounded,
              AppColors.warning,
            ),
            _buildStatVerticalDivider(),
            _buildStatItem(
              '152',
              'Trabajos',
              Icons.work_rounded,
              AppColors.primary,
            ),
            _buildStatVerticalDivider(),
            _buildStatItem(
              '98%',
              'Respuesta',
              Icons.bolt_rounded,
              AppColors.availableToggle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatVerticalDivider() {
    return Container(height: 30, width: 1, color: const Color(0xFFF1F3F4));
  }

  Widget _buildServicesSection(AppUser user) {
    final userServices = user.providerProfile?.services ?? [];
    final allCats = ServiceCategory.getAllServices();

    // Map existing strings back to categories
    final displayCategories = allCats
        .where((c) => userServices.contains(c.type.toString().split('.').last))
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.servicesAndRates,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showCategorySelection(user),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Editar'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (displayCategories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('No has seleccionado servicios aún')),
            )
          else
            ...displayCategories
                .map((c) => _buildServiceTile(user, c))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildServiceTile(AppUser user, ServiceCategory category) {
    final typeString = category.type.toString().split('.').last;
    final price =
        user.providerProfile?.servicePrices[typeString] ?? category.basePrice;

    return InkWell(
      onTap: () => _editServicePrice(user, category),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F3F4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Color(category.color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(category.icon, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    category.description,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text(
                  '\$${price.toStringAsFixed(0)}/hr',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilitySection() {
    final days = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁ', 'DOM'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.availability,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('Configurar')),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: days.map((day) {
                bool isSelected = day != 'VIE' && day != 'SÁ' && day != 'DOM';
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF1F3F4)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        day,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '09-18',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBioSection(AppUser user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Descripción Pública',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: () => _editBio(user),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Editar'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF1F3F4)),
            ),
            child: Text(
              user.providerProfile?.bio ??
                  'Escribe una breve descripción para que tus clientes te conozcan mejor.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: user.providerProfile?.bio != null
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGallerySection(AppUser user) {
    final gallery = List<String>.from(
      user.providerProfile?.gallery ?? <String>[],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.workGallery,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (gallery.isNotEmpty)
                TextButton(onPressed: () {}, child: const Text('Ver todos')),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: gallery.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return InkWell(
                  onTap: () => _uploadGalleryImage(user),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                        style: BorderStyle.solid,
                        width: 1,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Añadir',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final imageStr = gallery[index - 1];
              final bool isBase64 = !imageStr.startsWith('http');

              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: isBase64
                          ? Image.memory(
                              base64Decode(imageStr),
                              fit: BoxFit.cover,
                            )
                          : Image.network(imageStr, fit: BoxFit.cover),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      onTap: () => _deleteGalleryImage(user, imageStr),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
